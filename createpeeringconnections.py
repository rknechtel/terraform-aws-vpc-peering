
# ************************************************************************
# Script: createpeeringconnections.py
# Author: Richard Knechtel
# Date: 07/20/2021
# Description: This lambda will create VPC peering connections Route Table Entries
# Python Version: 3.11.x
#
# References:
# https://github.com/awsdocs/aws-doc-sdk-examples/tree/master/python/example_code/lambda/boto_client_examples
# https://aws-lambda-for-python-developers.readthedocs.io/en/latest/02_event_and_context
#
#
#************************************************************************
#---------------------------------------------------------[Imports]------------------------------------------------------
import boto3
import json
import logging
import os

#---------------------------------------------------------[Logging Initializations]--------------------------------------------------------

logger = logging.getLogger()
logger.setLevel(logging.INFO)

#---------------------------------------------------------[Lambda Handler ]--------------------------------------------------------

# ###################################################################################
# Function: lambda_handler
def lambda_handler(event, context):

  """
  Function: lambda_handler
  Description: This is the Lambda Entry Point \n
  Parameters: event: Lambda Event (JSON - dict)
              context: Lambda Context
    deletedbinstance(event, context)
  Available Functions: 
  Return: None
  """


  vpc = os.environ['vpc']
  peer_id = os.environ['peer_id']
  peer_cidr = os.environ['peer_cidr']

  tables_to_route = []
  tables_to_update = []
  
  # Create boto3 clients/Resources:
  ec2Client = boto3.client('ec2')
  ec2Resource = boto3.resource('ec2')
  lambdaClient = boto3.client('lambda')
    
  ec2Response = ec2Client.describe_route_tables(Filters=[ { 'Name': 'vpc-id', 'Values': [ vpc ] }, ])
  routeTables = ec2Response['RouteTables']
  
  for routetable in routeTables:
    # Ignoring endpoint routes for now.
    destinations = [
          route['DestinationCidrBlock'] 
          for route in routetable['Routes']
            if 'DestinationCidrBlock' in route.keys()
          ]

    table_id = routetable['RouteTableId']

    if peer_cidr not in destinations: 
      tables_to_route.append(table_id)
    else:
      idx = destinations.index(peer_cidr)
      if routetable['Routes'][idx]['VpcPeeringConnectionId'] != peer_id:
        tables_to_update.append(table_id)


  for tableroute in tables_to_route:
    table = ec2Resource.RouteTable(tableroute)
    ec2route = table.create_route(DestinationCidrBlock=peer_cidr, VpcPeeringConnectionId=peer_id)
    # RSK: create_route call will return a boolean or else it returns an error if it fails.
    # No need to do anything with response.
    # See: https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/ec2/client/create_route.html

  print(f'Tables Routed: {str(tables_to_route)}') 
  print(f'Tables Rerouted: {str(tables_to_update)}')
  
  
  lambda_function = lambdaClient.get_function(FunctionName=context.function_name)
  lambda_function_arn = lambda_function['Configuration']['FunctionArn']
  lambda_tags = lambdaClient.list_tags(Resource=lambda_function_arn)

  iteration = int(lambda_tags['Tags']['RunTimes'])
    
  if len(tables_to_route) > 0: 
    iteration = -1

  lambdatag_response = lambdaClient.tag_resource(Resource=lambda_function_arn, Tags={'RunTimes': str(iteration+1)})
  # RSK: The "tag_resource" call does not return anything so nothing to do with the repsonse.
  # See: https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/lambda/client/tag_resource.html
      
  if iteration > 10: 
    if len(tables_to_route) < 1 and len(tables_to_update) < 1:
      if event['detail-type'] == 'Scheduled Event':
        event_name = event['resources'][0].split('/')[-1]
        logging.info('Disabling CloudWatchEvent: {0}'.format(event_name))
        cloudwatchClient = boto3.client('events')
        cloudwatch_response = cloudwatchClient.disable_rule(Name = event_name)
        # RSK: The "disble_rule" call does not return anything so nothing to do with the repsonse.
        # See: https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/events.html#EventBridge.Client.disable_rule

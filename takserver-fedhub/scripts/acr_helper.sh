#!/bin/bash

# login to azure before running this script
# az login --use-device-code

acr="18abctak"

acr_login_server=$(az acr show --name $acr --query loginServer --output tsv)

docker_user=$(az acr credential show --name $acr --query username --output tsv)

docker_password=$(az acr credential show --name $acr --query "passwords[0].value" --output tsv)

kubectl -n tak create secret docker-registry acr-creds --docker-server=$acr_login_server \
  --docker-username=$docker_user \
  --docker-password=$docker_password 
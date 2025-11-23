#!/bin/bash

sudo service postgresql start

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"


echo -e "\n~~~ MY SALON ~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

# List services
$PSQL "SELECT CONCAT(service_id, ') ', name) FROM services;"

GET_SERVICES() {
  $PSQL "SELECT service_id FROM services;"
}
GET_PHONE_NUMBERS() {
  $PSQL "SELECT phone FROM customers;"
}


mapfile -t array < <(GET_SERVICES)

match=false
while [[ $match == "false" ]]
do
  read SERVICE_ID_SELECTED
  for i in ${array[@]}
  do
    if [[ "$SERVICE_ID_SELECTED" = "$i" ]]
    then
      match=true
      break
    fi
  done
  if [[ "$match" == "false" ]]
  then
    echo -e "I could not find that service. What would you like today? "
    $PSQL "SELECT CONCAT(service_id, ') ', name) FROM services;"
    # read SERVICE_ID_SELECTED
  fi
done

mapfile -t numbers < <(GET_PHONE_NUMBERS)
echo -e "What's your phone number? "
read CUSTOMER_PHONE

found=false
for n in ${numbers[@]}
do
  if [[ "$n" == "$CUSTOMER_PHONE" ]]
  then
    found=true
    break
  fi
done

if [[ "$found" == true ]]
then
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")
else
  echo -e "I don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME
  $PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE');"
fi

SERVICE=$($PSQL "SELECT name FROM SERVICES WHERE service_id='$SERVICE_ID_SELECTED';")
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE name='$CUSTOMER_NAME'")
echo -e "What time would you like your $SERVICE, $CUSTOMER_NAME?"
read SERVICE_TIME

$PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES('$CUSTOMER_ID', '$SERVICE_ID_SELECTED', '$SERVICE_TIME');"

echo -e "I have put you down for a $SERVICE at $SERVICE_TIME, $CUSTOMER_NAME."





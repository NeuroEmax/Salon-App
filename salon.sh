#!/bin/bash
PSQL="psql -U freecodecamp -d salon -t -c "

MENU_BAR() {
  echo -e $1
  SERVICES
}

SERVICES() {
  echo -e "\nWhat service would you like us to render you?"
  echo "$($PSQL "SELECT * FROM services")" | while IFS=" | " read NUMBER SERVICE; do
    echo "$NUMBER) $SERVICE"
  done

  read SERVICE_ID_SELECTED
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]; then
    #SERVICES
    MENU_BAR "\nKindly enter a valid number\n"
  else
    SERVICE_ID="$($PSQL "SELECT service_id FROM services WHERE service_id = $SERVICE_ID_SELECTED")"
    if [[ -z $SERVICE_ID ]]; then
      MENU_BAR "\nThe service_id $SERVICE_ID_SELECTED is not available.\nKindly enter a valid service id from the options below."
    else
      APPOINTMENT $SERVICE_ID
    fi
  fi
}

APPOINTMENT() {
  SERVICE_ID=$1
  #Request for phone number
  echo -e "\nKindly provide your phone number"
  read CUSTOMER_PHONE
  CUSTOMER_ID="$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")"
  #If phone number doesn't exist, get the customers name
  if [[ -z $CUSTOMER_ID ]]; then
    echo -e "\nKindly provide your name"
    read CUSTOMER_NAME
    INSERT_MESSAGE="$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME') ")"
    CUSTOMER_ID="$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE' ")"
  fi
  echo -e "\n Kindly provide the time you would like to come today"
  read SERVICE_TIME
  INSERT_MESSAGE="$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID, '$SERVICE_TIME')")"
  SERVICE_NAME="$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID" )"
  echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}


MENU_BAR "Welcome to Emmanuel Robotic Salon. Below are the list of services we offer.\n"
#! /bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c" 

echo -e "\n~~~~~ MY SALON ~~~~~\n"


MAIN_MENU(){
  if [[ -z $1 ]]
  then
    echo -e "Welcome to My Salon, how can I help you?\n"
  else
    echo  -e "\n$1"
  fi
  # display available services
  SERVICES_RESULT=$($PSQL "SELECT * FROM services")
  echo "$SERVICES_RESULT" | while read SEVICE_ID BAR SERVICE
  do
    echo "$SEVICE_ID) $SERVICE"
  done
  
  # get the needed service form the user
  read SERVICE_ID_SELECTED

  # check if service exist
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  if [[ -z $SERVICE_NAME ]]
  then
    # return to main menu if the selected service doesn't exist
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    # get the phone number
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE
    # check if the phone exist
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    if [[ -z $CUSTOMER_NAME ]]
    then
     # enter the new customer name
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME
      # save the new customer name and phone into the data base
      CUSTOMER_INSERT_RESULT=$($PSQL "INSERT INTO customers (phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
    fi
    # enter appointment time
    echo -e "\nWhat time would you like your cut, "$( echo $CUSTOMER_NAME | sed -E 's/^ *| *$//g')"?"
    read SERVICE_TIME

    # insert the appointment
    # get the customer_id
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    APPOINT_INSERT_RESULT=$($PSQL "INSERT INTO appointments(service_id, customer_id, time) VALUES ($SERVICE_ID_SELECTED, $CUSTOMER_ID, '$SERVICE_TIME')")
    echo -e "\nI have put you down for a "$( echo $SERVICE_NAME | sed -E 's/^ *| *$//g')" at $SERVICE_TIME, "$( echo $CUSTOMER_NAME | sed -E 's/^ *| *$//g')"."

  fi

  
}

MAIN_MENU
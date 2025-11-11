#!/bin/bash

pg="psql -X -U freecodecamp -d salon -tc"

get_srv_id() {
    if [[ $1 ]]; then
        echo -e "\n$1"
    fi

    ls_srv=$($pg "SELECT * FROM services")
    echo "$ls_srv" | while read id bar srv; do
        id=$(echo $id | sed 's/ //g')
        name=$(echo $srv | sed 's/ //g')
        echo "$id) $srv"
    done

    read SERVICE_ID_SELECTED
    case $SERVICE_ID_SELECTED in [1-5]) do_srv ;;
        *) get_srv_id "I could not find that service. What would you like today?" ;;
    esac
}

do_srv() {
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE
    name=$($pg "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    CUSTOMER_NAME=$(echo $name | sed 's/ //g')

    if [[ -z $name ]]; then
        echo -e "\nI don't have a record for that phone number, what's your name?"
        read CUSTOMER_NAME
        name=$(echo $CUSTOMER_NAME | sed 's/ //g')
        saved=$($pg "INSERT INTO customers(name, phone) VALUES('$name', '$CUSTOMER_PHONE')")
    fi

    get_srv_name=$($pg "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
    srv_name=$(echo $get_srv_name | sed 's/ //g')
    cid=$($pg "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

    echo -e "\nWhat time would you like your $srv_name, $CUSTOMER_NAME?"
    read SERVICE_TIME
    saved=$($pg "INSERT INTO appointments (customer_id, service_id, time) VALUES ($cid, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
    
    if [[ $saved == "INSERT 0 1" ]]; then
        echo -e "\nI have put you down for a $srv_name at $SERVICE_TIME, $CUSTOMER_NAME."
    fi
}

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?"
get_srv_id

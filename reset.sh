#!/bin/bash

pg="psql -X -U freecodecamp -d salon -tc"

$pg "DELETE FROM appointments;"
$pg "DELETE FROM customers;"

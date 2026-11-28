grammar BEGIN;

import common;

beginStatement
    : (BEGIN | START TRANSACTION) ';'
    ;

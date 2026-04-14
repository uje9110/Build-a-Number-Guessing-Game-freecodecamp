#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo -e "Number Guessing Game"
echo -e "\nEnter your username:"

# Get username
read USERNAME
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME' ")

if [[ -z $USER_ID ]]
  then 
  INSERT_USERNAME=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME') ")
  USERNAME=$($PSQL "SELECT username FROM users WHERE username='$USERNAME' ")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME' ")
  echo "Welcome, $USERNAME! It looks like this is your first time here."

  else
  USERNAME=$($PSQL "SELECT username FROM users WHERE username='$USERNAME' ")
  GAMES_COUNT=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id='$USER_ID' ")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id='$USER_ID' ")
  echo "Welcome back, $USERNAME! You have played $GAMES_COUNT games, and your best game took $BEST_GAME guesses."
fi

GUESS_GAME () {
  # Random number
  if [[ -z $1 ]] 
    then
    RANDOM_NUMBER=$(( RANDOM % 1000 + 1 ))
    
    else
    RANDOM_NUMBER=$1
  fi

  # Guess count
  if [[ -z $2 ]] 
    then
    GUESS_COUNT=0
  
    else
    GUESS_COUNT=$2
  fi

  if [[ -z $1 && -z $2 ]]
    then
    echo -e "\nGuess the secret number between 1 and 1000:"
  fi

  read GUESS

  while [[ ! $GUESS =~ ^[0-9]+$ ]]
  do
    echo -e "\nThat is not an integer, guess again:"
    read GUESS
  done

  ((GUESS_COUNT++))

  if [[ $GUESS -gt $RANDOM_NUMBER ]]
    then
    echo -e "\nIt's lower than that, guess again:"
    GUESS_GAME $RANDOM_NUMBER $GUESS_COUNT

  elif [[ $GUESS -lt $RANDOM_NUMBER ]]
    then
    echo -e "\nIt's higher than that, guess again:"
    GUESS_GAME $RANDOM_NUMBER $GUESS_COUNT

  else
    # Create game and insert to database
    GAME=$($PSQL "INSERT INTO games(guesses, user_id) VALUES($GUESS_COUNT, $USER_ID)")
    echo -e "\nYou guessed it in $GUESS_COUNT tries. The secret number was $RANDOM_NUMBER. Nice job!"
    return
    
  fi
}

GUESS_GAME

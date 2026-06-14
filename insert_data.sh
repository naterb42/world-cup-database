#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
# $($PSQL "TRUNCATE TABLE games, teams")

csv_file="games.csv"

# Parse the games file
while IFS=',' read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS; do
  # Skip the header row
  if [[ $YEAR != 'year' ]]
  then
    # Check if the winner exists
    WINNER_SEARCH_RESULT=$($PSQL "SELECT name FROM teams WHERE name='$WINNER'")
    # If not, insert the winner
    if [[ -z $WINNER_SEARCH_RESULT ]] 
    then
      INSERT_WINNER_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER')")
    fi

    # Check if the opponent exists
    OPPONENT_SEARCH_RESULT=$($PSQL "SELECT name FROM teams WHERE name='$OPPONENT'")
    # If not, insert the opponent
    if [[ -z $OPPONENT_SEARCH_RESULT ]]
    then
      INSERT_OPPONENT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')")
    fi


    # Get the winner and opponent IDs
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")

    # Insert the remaining data into the games table
    INSERT_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)")
    echo "Inserted Data"
  fi
done < "$csv_file"
echo "Done."
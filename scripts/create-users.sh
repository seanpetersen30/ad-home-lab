#!/bin/bash
# create-users.sh
# Creates LabCorp users from users.csv: puts each one in their department's
# OU, adds them to their groups, and forces a password change at first sign-in.
# Run on dc1 with: sudo ./create-users.sh
#
# I wrote this script with the help of AI as a way to learn Bash for this lab.
# The comments explain what each part does.

# Ask for one temporary password for all the new users.
# -s hides it while typing, so it never shows on screen and is never saved in this file.
read -s -p "Temporary password for new users: " TEMP_PASS
echo   # move to a new line after the hidden input

# Skip the CSV's header row (tail -n +2), then read one user per line.
# IFS=, splits each line on commas into first name, last name, department, and title.
tail -n +2 users.csv | while IFS=, read -r first last dept title; do

  # Build the username as first.last in lowercase (,, makes it lowercase).
  # Example: Priya Shah becomes priya.shah
  user="${first,,}.${last,,}"
  echo "Creating $user in $dept..."

  # Create the account with its details, put it in the department's OU
  # (for example Corp > Staff > Sales), and make the user pick a new
  # password the first time they sign in.
  samba-tool user create "$user" "$TEMP_PASS" \
    --given-name="$first" --surname="$last" \
    --job-title="$title" --department="$dept" --company="LabCorp" \
    --userou="OU=$dept,OU=Staff,OU=Corp" \
    --must-change-at-next-login

  # Add the user to their department's security group and the company-wide group.
  samba-tool group addmembers "SG-$dept" "$user"
  samba-tool group addmembers "SG-AllStaff" "$user"
done

echo "Done."

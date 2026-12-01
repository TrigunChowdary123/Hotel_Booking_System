#!/bin/bash

#!/bin/bash

# =================================
# CHECK-IN / CHECK-OUT MODULE
# =================================

BOOKING_DB="database/bookings.txt"
ROOM_DB="database/rooms.txt"

# ---------------------------------
# 1. SEARCH BOOKING
# ---------------------------------

search_booking() {

    read -rp "Enter Booking ID: " id

    if grep -q "^$id|" "$BOOKING_DB"; then

        echo "Booking Found!"

        grep "^$id|" "$BOOKING_DB" | awk -F'|' '{
            print "Booking ID : " $1
            print "Room Number: " $2
            print "Customer ID: " $3
            print "Check-in   : " $4
            print "Check-out  : " $5
            print "Status     : " $6
        }'

    else
        echo "Booking not found!"
    fi
}

# ---------------------------------
# 2. CHECK-IN
# ---------------------------------

check_in() {

    read -rp "Enter Booking ID: " id

    if ! grep -q "^$id|" "$BOOKING_DB"; then
        echo "Booking not found!"
        return
    fi

    status=$(grep "^$id|" "$BOOKING_DB" | cut -d'|' -f6)
    room=$(grep "^$id|" "$BOOKING_DB" | cut -d'|' -f2)
    checkin=$(grep "^$id|" "$BOOKING_DB" | cut -d'|' -f4)
    checkout=$(grep "^$id|" "$BOOKING_DB" | cut -d'|' -f5)

    if [[ "$status" != "Booked" ]]; then
        echo "Check-in not allowed!"
        echo "Booking status: $status"
        return
    fi

    # Check room availability

    if ! grep -q "^$room|.*|Available|" "$ROOM_DB"; then
        echo "Room is unavailable or under maintenance!"
        return
    fi

    # Check dates

    today=$(date +%F)

    if ! date -d "$checkin" >/dev/null 2>&1 ||
       ! date -d "$checkout" >/dev/null 2>&1 ||
       [[ "$checkin" < "$today" && "$today" != "$checkin" ]] ||
       [[ "$today" < "$checkin" || "$today" == "$checkout" || "$today" > "$checkout" ]]; then
        echo "Check-in is not allowed on this date!"
        return
    fi

    # Update booking status

    sed -i "s/^$id|/TEMP|/" "$BOOKING_DB"
    sed -i "s/^TEMP|/$(grep "^TEMP|" "$BOOKING_DB" | cut -d'|' -f1)|/" "$BOOKING_DB"

    sed -i "/^$id|/s/Booked$/Checked-In/" "$BOOKING_DB"

    echo "Guest checked in successfully!"

}

# ---------------------------------
# 3. CHECK-OUT
# ---------------------------------

check_out() {

    read -rp "Enter Booking ID: " id

    if ! grep -q "^$id|" "$BOOKING_DB"; then
        echo "Booking not found!"
        return
    fi

    status=$(grep "^$id|" "$BOOKING_DB" | cut -d'|' -f6)

    if [[ "$status" != "Checked-In" ]]; then
        echo "Check-out not allowed!"
        echo "Guest has not checked in."
        return
    fi

    sed -i "/^$id|/s/Checked-In$/Checked-Out/" "$BOOKING_DB"

    echo "Guest checked out successfully!"

}

# ---------------------------------
# 4. MAIN MENU
# ---------------------------------

checkin_checkout_menu() {

    while true
    do
        echo
        echo "================================"
        echo "     CHECK-IN / CHECK-OUT"
        echo "================================"
        echo "1. Guest Check-in"
        echo "2. Guest Check-out"
        echo "3. Search Booking"
        echo "4. Back to Main Menu"
        echo "================================"

        read -rp "Enter your choice: " choice

        case $choice in

            1)
                check_in
                ;;

            2)
                check_out
                ;;

            3)
                search_booking
                ;;

            4)
                break
                ;;

            *)
                echo "Invalid choice!"
                ;;

        esac

    done
}


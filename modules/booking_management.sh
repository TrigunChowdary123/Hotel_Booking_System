
#!/bin/bash

BOOKING_DB="database/bookings.txt"
ROOM_DB="database/rooms.txt"
CUSTOMER_DB="database/customers.txt"

# Create a booking
create_booking() {
    local customer room checkin checkout id

    read -rp "Enter customer ID: " customer
    read -rp "Enter room number: " room

    # Check customer
    if ! grep -q "^${customer}|" "$CUSTOMER_DB" ||
       [[ ! "$customer" =~ ^C[0-9]+$ ]]; then
        echo "Customer not found!"
        return
    fi

    # Check room
    if [[ ! "$room" =~ ^[1-9][0-9]*$ ]] ||
       ! grep -q "^${room}|[^|]*|Available|" "$ROOM_DB"; then
        echo "Room not found or under maintenance!"
        return
    fi

    read -rp "Check-in (YYYY-MM-DD): " checkin
    read -rp "Check-out (YYYY-MM-DD): " checkout

    # Validate dates
    if [[ "$(date -d "$checkin" +%F 2>/dev/null)" != "$checkin" ||
          "$(date -d "$checkout" +%F 2>/dev/null)" != "$checkout" ||
          -z "$checkin" || -z "$checkout" ]]; then
        echo "Invalid date!"
        return
    fi

    if [[ "$checkin" < "$(date +%F)" ||
          ! "$checkout" > "$checkin" ]]; then
        echo "Invalid booking period!"
        return
    fi

    # Prevent double booking
    if awk -F'|' -v r="$room" -v s="$checkin" -v e="$checkout" '
        $2 == r && $6 == "Booked" && s < $5 && e > $4 {
            found = 1
        }
        END { exit !found }
    ' "$BOOKING_DB"; then
        echo "Room is already booked for these dates!"
        return
    fi

    # Generate booking ID
    id=$(printf "B%03d" "$(( $(wc -l < "$BOOKING_DB") + 1 ))")

    if echo "$id|$room|$customer|$checkin|$checkout|Booked" >> "$BOOKING_DB"; then
        echo "Booking successful! Booking ID: $id"
    else
        echo "Unable to save booking!"
    fi
}


# View all bookings
view_bookings() {
    if [[ ! -s "$BOOKING_DB" ]]; then
        echo "No bookings found!"
    else
        printf "%-8s %-8s %-12s %-12s %-12s %-12s\n" \
            "ID" "ROOM" "CUSTOMER" "CHECK-IN" "CHECK-OUT" "STATUS"

        awk -F'|' '{
            printf "%-8s %-8s %-12s %-12s %-12s %-12s\n",
                $1,$2,$3,$4,$5,$6
        }' "$BOOKING_DB"
    fi
}


# Search booking
search_booking() {
    local id

    read -rp "Enter booking ID: " id

    if [[ "$id" =~ ^B[0-9]+$ ]]; then
        grep "^${id}|" "$BOOKING_DB" || echo "Booking not found!"
    else
        echo "Invalid booking ID!"
    fi
}


# Cancel booking
cancel_booking() {
    local id

    read -rp "Enter booking ID: " id

    if [[ "$id" =~ ^B[0-9]+$ ]] &&
       grep -q "^${id}|.*|Booked$" "$BOOKING_DB"; then

        if sed -i "/^${id}|/s/|Booked$/|Cancelled/" "$BOOKING_DB"; then
            echo "Booking cancelled successfully!"
        else
            echo "Cancellation failed!"
        fi
    else
        echo "Booking not found or already cancelled!"
    fi
}


# Booking menu
booking_menu() {
    local choice

    touch "$BOOKING_DB" || return

    while true
    do
        echo
        echo "=============================="
        echo "      BOOKING MANAGEMENT"
        echo "=============================="
        echo "1. Book Room"
        echo "2. View Bookings"
        echo "3. Search Booking"
        echo "4. Cancel Booking"
        echo "5. Back to Main Menu"

        read -rp "Enter choice: " choice || return

        case "$choice" in
            1) create_booking ;;
            2) view_bookings ;;
            3) search_booking ;;
            4) cancel_booking ;;
            5) return ;;
            *) echo "Invalid choice!" ;;
        esac
    done
}


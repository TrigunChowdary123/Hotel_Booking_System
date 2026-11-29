
#!/bin/bash

# Database files
REPORT_DB="$(cd "$(dirname "${BASH_SOURCE[0]}")/../database" && pwd)"

# 1. Room Report
room_report() {
    echo "========== ROOM REPORT =========="

    echo "Total Rooms: $(wc -l < "$REPORT_DB/rooms.txt")"

    echo "AC Rooms: $(grep -c '|AC|' "$REPORT_DB/rooms.txt")"

    echo "Non-AC Rooms: $(grep -c '|Non-AC|' "$REPORT_DB/rooms.txt")"

    echo "Maintenance Rooms: $(grep -c '|Maintenance|' "$REPORT_DB/rooms.txt")"
}

# 2. Customer Report
customer_report() {
    echo "========== CUSTOMER REPORT =========="

    echo "Total Customers: $(wc -l < "$REPORT_DB/customers.txt")"
}

# 3. Booking Report
booking_report() {
    echo "========== BOOKING REPORT =========="

    echo "Total Bookings: $(wc -l < "$REPORT_DB/bookings.txt")"

    echo "Booked: $(grep -c '|Booked$' "$REPORT_DB/bookings.txt")"

    echo "Checked-In: $(grep -c '|Checked-In$' "$REPORT_DB/bookings.txt")"

    echo "Checked-Out: $(grep -c '|Checked-Out$' "$REPORT_DB/bookings.txt")"

    echo "Cancelled: $(grep -c '|Cancelled$' "$REPORT_DB/bookings.txt")"
}

# 4. Revenue Report
revenue_report() {
    echo "========== REVENUE REPORT =========="

    awk -F'|' '
    $3 == "Paid" {paid += $2}
    $3 == "Pending" {pending += $2}

    END {
        printf "Total Revenue: Rs. %.2f\n", paid
        printf "Pending Payments: Rs. %.2f\n", pending
        printf "Total Billed: Rs. %.2f\n", paid + pending
    }
    ' "$REPORT_DB/payments.txt"
}

# 5. Daily Occupancy Report
occupancy_report() {
    local day total occupied

    echo "========== OCCUPANCY REPORT =========="

    day=$(date +%F)

    total=$(grep -c '|Available|' "$REPORT_DB/rooms.txt")

    occupied=$(awk -F'|' -v day="$day" '
        $4 <= day && day < $5 &&
        ($6 == "Booked" || $6 == "Checked-In") {
            rooms[$2] = 1
        }
        END {
            print length(rooms)
        }
    ' "$REPORT_DB/bookings.txt")

    echo "Date: $day"
    echo "Operational Rooms: $total"
    echo "Reserved Rooms: $occupied"
    echo "Available Rooms: $((total - occupied))"

    if [ "$total" -gt 0 ]; then
        echo "Occupancy Rate: $((occupied * 100 / total))%"
    else
        echo "Occupancy Rate: 0%"
    fi
}

# Reports Menu
reports_menu() {
    local choice

    while true
    do
        echo
        echo "================================"
        echo "         HOTEL REPORTS"
        echo "================================"
        echo "1. Room Report"
        echo "2. Customer Report"
        echo "3. Booking Report"
        echo "4. Revenue Report"
        echo "5. Daily Occupancy Report"
        echo "6. Back to Main Menu"
        echo "================================"

        read -rp "Enter your choice: " choice || return

        case "$choice" in
            1) room_report ;;
            2) customer_report ;;
            3) booking_report ;;
            4) revenue_report ;;
            5) occupancy_report ;;
            6) return ;;
            *) echo "Invalid choice!" ;;
        esac

        echo
        read -rp "Press Enter to continue..." || return
    done
}

# Run independently for testing
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    reports_menu
fi


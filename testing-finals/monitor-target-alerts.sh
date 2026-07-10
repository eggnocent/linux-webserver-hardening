#!/bin/bash

################################################################################
# Target VM Alert Monitoring Script
# Run this on the target VM while security tests are being performed
# Purpose: Monitor security alerts and system responses in real-time
################################################################################

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Configuration
MONITORING_DURATION="${1:-300}"  # Default 5 minutes
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
CAPTURE_DIR="/tmp/alert-capture-${TIMESTAMP}"

################################################################################
# Display Functions
################################################################################

print_header() {
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║ $(printf "%-62s" "$1") ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}"
}

print_section() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}$1${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_alert() {
    echo -e "${RED}[ALERT]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

print_monitor() {
    echo -e "${YELLOW}[MONITOR]${NC} $1"
}

################################################################################
# Pre-flight Checks
################################################################################

check_requirements() {
    print_section "PRE-FLIGHT CHECKS"

    print_info "Checking root access..."
    if [ "$EUID" -ne 0 ]; then
        echo -e "${RED}[ERROR]${NC} This script must run as root (use: sudo ./monitor-target-alerts.sh)"
        exit 1
    fi
    print_success "Running as root"

    print_info "Checking required services..."

    # Check portscan-monitor
    if systemctl is-active --quiet portscan-monitor; then
        print_success "portscan-monitor service is ACTIVE"
    else
        print_alert "portscan-monitor service is INACTIVE - alerts may not be captured"
        echo -e "${YELLOW}[INFO]${NC} To start: sudo systemctl start portscan-monitor"
    fi

    # Check if alert log exists
    if [ ! -f /var/log/portscan-alert.log ]; then
        print_alert "Alert log file doesn't exist yet (will be created on first alert)"
        touch /var/log/portscan-alert.log 2>/dev/null || true
    else
        print_success "Alert log file exists"
    fi

    # Check iptables
    print_info "Checking firewall status..."
    local iptables_rules=$(sudo iptables -S | wc -l)
    if [ "$iptables_rules" -gt 10 ]; then
        print_success "Firewall rules loaded ($iptables_rules rules)"
    else
        print_alert "Firewall may not be properly configured"
    fi

    echo ""
}

################################################################################
# System Status Capture
################################################################################

capture_system_status() {
    print_section "CAPTURING BASELINE SYSTEM STATUS"

    mkdir -p "$CAPTURE_DIR"

    print_info "Capturing interface statistics..."
    netstat -ni > "$CAPTURE_DIR/01-interface-stats-before.txt" 2>/dev/null || true
    print_success "Interface stats captured"

    print_info "Capturing connection states..."
    netstat -tan | grep ESTABLISHED | wc -l > "$CAPTURE_DIR/02-connections-before.txt"
    print_success "Connection count: $(cat $CAPTURE_DIR/02-connections-before.txt)"

    print_info "Capturing firewall statistics..."
    iptables -L -n -v > "$CAPTURE_DIR/03-iptables-counters-before.txt" 2>/dev/null || true
    print_success "Firewall counters captured"

    print_info "Capturing kernel logs (last 100 lines)..."
    journalctl -k -n 100 --no-pager > "$CAPTURE_DIR/04-kernel-logs-before.txt" 2>/dev/null || true
    print_success "Kernel logs captured"

    echo ""
}

################################################################################
# Real-time Monitoring Functions
################################################################################

monitor_portscan_alerts() {
    print_section "MONITORING PORTSCAN ALERTS"
    print_monitor "Watching: /var/log/portscan-alert.log (Ctrl+C to stop this section)"

    if [ ! -f /var/log/portscan-alert.log ]; then
        print_alert "Alert log doesn't exist yet - waiting for first alert..."
    fi

    # Show existing alerts
    if [ -f /var/log/portscan-alert.log ]; then
        local line_count=$(wc -l < /var/log/portscan-alert.log)
        if [ "$line_count" -gt 0 ]; then
            echo -e "${GREEN}Recent alerts (last 5):${NC}"
            tail -n 5 /var/log/portscan-alert.log | sed 's/^/  /'
        fi
    fi

    # Monitor for new alerts
    echo -e "\n${YELLOW}Waiting for new alerts...${NC}"
    timeout "$MONITORING_DURATION" tail -f /var/log/portscan-alert.log 2>/dev/null | while read -r line; do
        if [ -n "$line" ]; then
            print_alert "NEW ALERT: $line"
        fi
    done || true

    echo ""
}

monitor_portscan_service() {
    print_section "MONITORING PORTSCAN SERVICE STATUS"

    print_monitor "Service status (updating every 10 seconds for $MONITORING_DURATION seconds)..."

    local elapsed=0
    while [ $elapsed -lt "$MONITORING_DURATION" ]; do
        clear
        print_header "TARGET VM SECURITY MONITORING - $(date '+%H:%M:%S')"
        echo ""

        # Service status
        if systemctl is-active --quiet portscan-monitor; then
            print_success "portscan-monitor service: ACTIVE"
        else
            print_alert "portscan-monitor service: INACTIVE"
        fi

        # Service info
        echo -e "\n${CYAN}Service Details:${NC}"
        systemctl status portscan-monitor --no-pager 2>/dev/null | grep -E "Active:|Loaded:|Main PID:|Tasks:" | sed 's/^/  /'

        # tcpdump process
        echo -e "\n${CYAN}Monitoring Processes:${NC}"
        local tcpdump_pid=$(pgrep -f "tcpdump.*enp0s3" || echo "not running")
        if [ "$tcpdump_pid" != "not running" ]; then
            print_success "tcpdump monitoring: ACTIVE (PID $tcpdump_pid)"
        else
            print_alert "tcpdump monitoring: NOT ACTIVE"
        fi

        # Alert log status
        echo -e "\n${CYAN}Alert Log Status:${NC}"
        if [ -f /var/log/portscan-alert.log ]; then
            local alert_count=$(wc -l < /var/log/portscan-alert.log)
            echo "  Total alerts logged: $alert_count"
            if [ "$alert_count" -gt 0 ]; then
                echo -e "\n${CYAN}Last 3 alerts:${NC}"
                tail -n 3 /var/log/portscan-alert.log | sed 's/^/  /'
            fi
        else
            print_alert "Alert log not yet created"
        fi

        # Firewall packet counter
        echo -e "\n${CYAN}Firewall Activity:${NC}"
        local drop_count=$(iptables -L -v -n 2>/dev/null | grep "FINALPROJECT-DROP" | awk '{sum+=$2} END {print sum}' || echo "0")
        echo "  Packets dropped by firewall: $drop_count"

        # Network connections
        echo -e "\n${CYAN}Active Connections:${NC}"
        local conn_count=$(netstat -tan 2>/dev/null | grep ESTABLISHED | wc -l)
        echo "  ESTABLISHED connections: $conn_count"

        # Timing info
        echo -e "\n${CYAN}Monitoring Info:${NC}"
        echo "  Elapsed: ${elapsed}s / ${MONITORING_DURATION}s"
        echo "  Next refresh: in 10 seconds"
        echo "  Captured to: $CAPTURE_DIR"

        sleep 10
        ((elapsed+=10))
    done

    echo ""
}

monitor_kernel_logs() {
    print_section "MONITORING KERNEL LOGS"
    print_monitor "Watching kernel messages for security events (Ctrl+C to stop this section)"

    echo -e "${YELLOW}Waiting for kernel events (firewall logs, rate limiting events...)${NC}"
    timeout "$MONITORING_DURATION" journalctl -k -f 2>/dev/null | grep -E "FINALPROJECT|tcp|DROP|rate|limit" | while read -r line; do
        if [ -n "$line" ]; then
            print_monitor "$line"
        fi
    done || true

    echo ""
}

monitor_system_metrics() {
    print_section "MONITORING SYSTEM METRICS"
    print_monitor "Tracking system load, memory, and network during test period..."

    local elapsed=0
    local sample_file="$CAPTURE_DIR/system-metrics-during-test.txt"

    echo "Timestamp, Load, Memory%, Network_In, Network_Out" > "$sample_file"

    while [ $elapsed -lt "$MONITORING_DURATION" ]; do
        local load=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}')
        local mem_percent=$(free | grep Mem | awk '{printf("%.1f", ($3/$2) * 100)}')
        local net_stats=$(netstat -ni enp0s3 2>/dev/null | tail -n 1 | awk '{print $7","$8}' || echo "0,0")

        echo "$(date '+%H:%M:%S'), $load, $mem_percent, $net_stats" >> "$sample_file"

        echo -e "${YELLOW}[$(date '+%H:%M:%S')]${NC} Load: $load | Memory: ${mem_percent}% | Network: $net_stats"

        sleep 5
        ((elapsed+=5))
    done

    print_success "Metrics captured to: $sample_file"
    echo ""
}

################################################################################
# Post-monitoring Analysis
################################################################################

capture_final_status() {
    print_section "CAPTURING FINAL SYSTEM STATUS"

    print_info "Capturing interface statistics..."
    netstat -ni > "$CAPTURE_DIR/05-interface-stats-after.txt" 2>/dev/null || true
    print_success "Interface stats captured"

    print_info "Capturing connection states..."
    netstat -tan | grep ESTABLISHED | wc -l > "$CAPTURE_DIR/06-connections-after.txt"
    print_success "Connection count: $(cat $CAPTURE_DIR/06-connections-after.txt)"

    print_info "Capturing firewall statistics..."
    iptables -L -n -v > "$CAPTURE_DIR/07-iptables-counters-after.txt" 2>/dev/null || true
    print_success "Firewall counters captured"

    print_info "Capturing recent kernel logs..."
    journalctl -k -n 100 --no-pager > "$CAPTURE_DIR/08-kernel-logs-after.txt" 2>/dev/null || true
    print_success "Kernel logs captured"

    print_info "Capturing alert log snapshot..."
    if [ -f /var/log/portscan-alert.log ]; then
        cp /var/log/portscan-alert.log "$CAPTURE_DIR/09-portscan-alert-final.log"
        local alert_count=$(wc -l < /var/log/portscan-alert.log)
        print_success "Alert log captured ($alert_count alerts total)"
    fi

    echo ""
}

generate_monitoring_report() {
    print_section "GENERATING MONITORING REPORT"

    local report_file="$CAPTURE_DIR/MONITORING-REPORT.txt"

    {
        echo "╔════════════════════════════════════════════════════════════════╗"
        echo "║           TARGET VM SECURITY MONITORING REPORT                 ║"
        echo "╚════════════════════════════════════════════════════════════════╝"
        echo ""
        echo "Monitoring Timestamp: $(date)"
        echo "Monitoring Duration: ${MONITORING_DURATION}s"
        echo "Capture Directory: $CAPTURE_DIR"
        echo ""

        echo "SUMMARY OF FINDINGS:"
        echo "───────────────────────────────────────────────────────────────"

        # Count alerts
        if [ -f "$CAPTURE_DIR/09-portscan-alert-final.log" ]; then
            local alert_count=$(wc -l < "$CAPTURE_DIR/09-portscan-alert-final.log")
            echo "✓ Port Scan Alerts Captured: $alert_count"
            echo ""
            echo "Alert Samples:"
            head -n 5 "$CAPTURE_DIR/09-portscan-alert-final.log" | sed 's/^/  /'
        else
            echo "✗ No port scan alerts were captured"
        fi

        echo ""
        echo "FIREWALL ACTIVITY:"
        echo "───────────────────────────────────────────────────────────────"

        if [ -f "$CAPTURE_DIR/03-iptables-counters-before.txt" ] && [ -f "$CAPTURE_DIR/07-iptables-counters-after.txt" ]; then
            echo "Firewall rules are active and monitoring traffic."
            echo ""
            echo "Rules with traffic:"
            diff -u "$CAPTURE_DIR/03-iptables-counters-before.txt" "$CAPTURE_DIR/07-iptables-counters-after.txt" | grep -E "^\+" || echo "  (No changes detected)"
        fi

        echo ""
        echo "CONNECTION METRICS:"
        echo "───────────────────────────────────────────────────────────────"
        echo "Connections before test: $(cat $CAPTURE_DIR/02-connections-before.txt 2>/dev/null || echo 'N/A')"
        echo "Connections after test: $(cat $CAPTURE_DIR/06-connections-after.txt 2>/dev/null || echo 'N/A')"

        echo ""
        echo "CAPTURED FILES:"
        echo "───────────────────────────────────────────────────────────────"
        ls -lh "$CAPTURE_DIR"/ | tail -n +2 | awk '{print "  "$9" ("$5")"}'

        echo ""
        echo "NEXT STEPS:"
        echo "───────────────────────────────────────────────────────────────"
        echo "1. Review captured logs in: $CAPTURE_DIR"
        echo "2. Compare before/after metrics"
        echo "3. Check alert timestamps against test timeline"
        echo "4. Archive captures for documentation"

    } | tee "$report_file"

    print_success "Report generated: $report_file"
}

################################################################################
# Main Menu
################################################################################

show_menu() {
    clear
    print_header "TARGET VM SECURITY MONITORING SUITE"
    echo ""
    echo "Select monitoring option:"
    echo ""
    echo "  ${CYAN}1)${NC} Full Monitoring (all options)"
    echo "  ${CYAN}2)${NC} Portscan Alerts Only"
    echo "  ${CYAN}3)${NC} Service & Metrics Monitoring"
    echo "  ${CYAN}4)${NC} Kernel Logs Only"
    echo "  ${CYAN}5)${NC} System Metrics Only"
    echo ""
    echo "  ${CYAN}0)${NC} Exit"
    echo ""
    read -p "Choose option [0-5]: " choice
}

################################################################################
# Main Execution
################################################################################

main() {
    if [ "$#" -gt 0 ] && [ "$1" = "-auto" ]; then
        # Auto mode: run full monitoring
        choice=1
    else
        show_menu
    fi

    case $choice in
        1)
            check_requirements
            capture_system_status
            monitor_portscan_service &
            BG_PID=$!
            sleep 2
            wait $BG_PID
            capture_final_status
            generate_monitoring_report
            ;;
        2)
            check_requirements
            monitor_portscan_alerts
            ;;
        3)
            check_requirements
            capture_system_status
            monitor_system_metrics
            capture_final_status
            generate_monitoring_report
            ;;
        4)
            check_requirements
            monitor_kernel_logs
            ;;
        5)
            check_requirements
            monitor_system_metrics
            ;;
        0)
            print_info "Exiting..."
            exit 0
            ;;
        *)
            print_alert "Invalid option"
            sleep 1
            main
            ;;
    esac

    echo ""
    echo -e "${GREEN}Monitoring Complete!${NC}"
    echo -e "All captures saved to: ${CYAN}$CAPTURE_DIR${NC}"
    echo ""
    echo "Review findings in: $CAPTURE_DIR/MONITORING-REPORT.txt"
}

# Run main function
main "$@"

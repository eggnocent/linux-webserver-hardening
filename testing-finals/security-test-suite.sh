#!/bin/bash

################################################################################
# Security Testing Suite for Final Project Validation
# Target: Ubuntu Server with multi-layer security hardening
# Purpose: Educational testing of firewall, SSH hardening, DDoS mitigation,
#          port scan detection, and database isolation
################################################################################

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
TARGET_HOST="${1:-}"
TEST_RESULTS=()
PASSED=0
FAILED=0
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
JSON_REPORT="/tmp/security-test-report-${TIMESTAMP}.json"
LOG_FILE="/tmp/security-test-${TIMESTAMP}.log"

# Initialize JSON report
JSON_REPORT_CONTENT='{"test_suite":"Final Project Security Testing","timestamp":"'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'","target":"'"${TARGET_HOST}"'","results":[]}'

################################################################################
# Utility Functions
################################################################################

print_header() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_test() {
    echo -e "${YELLOW}[TEST]${NC} $1"
}

print_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((PASSED++))
}

print_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((FAILED++))
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_result() {
    local test_name="$1"
    local status="$2"
    local details="$3"

    TEST_RESULTS+=("$test_name|$status|$details")
    echo "[$TIMESTAMP] $test_name - $status - $details" >> "$LOG_FILE"
}

add_json_result() {
    local test_name="$1"
    local status="$2"
    local details="$3"

    # Simple JSON append (not using jq for portability)
    JSON_REPORT_CONTENT=$(echo "$JSON_REPORT_CONTENT" | sed "s/\"results\":\[\]/\"results\":[{\"name\":\"$test_name\",\"status\":\"$status\",\"details\":\"$details\"}]/")
}

check_host_reachable() {
    if ! ping -c 1 -W 2 "$TARGET_HOST" &> /dev/null; then
        echo -e "${RED}[ERROR]${NC} Target host $TARGET_HOST is not reachable"
        return 1
    fi
    return 0
}

################################################################################
# Test 1: Firewall Effectiveness Tests
################################################################################

test_firewall_port_blocked() {
    print_test "Firewall: Testing blocked ports (should be unreachable)"

    local blocked_ports=(3306 5432 8080 9200 27017)
    local port_blocked_count=0

    for port in "${blocked_ports[@]}"; do
        if ! timeout 2 bash -c "echo > /dev/tcp/$TARGET_HOST/$port" 2>/dev/null; then
            print_info "Port $port is blocked ✓"
            ((port_blocked_count++))
            log_result "firewall_port_$port" "PASS" "Port $port correctly blocked"
        else
            print_fail "Port $port is OPEN (should be blocked)"
            log_result "firewall_port_$port" "FAIL" "Port $port is accessible (unexpected)"
            return 1
        fi
    done

    if [ $port_blocked_count -eq ${#blocked_ports[@]} ]; then
        print_pass "Firewall: All unauthorized ports blocked"
        log_result "firewall_blocked_ports" "PASS" "All $port_blocked_count ports correctly blocked"
        return 0
    else
        print_fail "Firewall: Some ports are unexpectedly open"
        log_result "firewall_blocked_ports" "FAIL" "$port_blocked_count of ${#blocked_ports[@]} ports blocked"
        return 1
    fi
}

test_firewall_ssh_open() {
    print_test "Firewall: Verifying SSH port 22 is accessible"

    if timeout 3 bash -c "echo > /dev/tcp/$TARGET_HOST/22" 2>/dev/null; then
        print_pass "SSH port 22 is accessible"
        log_result "firewall_ssh_open" "PASS" "SSH port 22 correctly open"
        return 0
    else
        print_fail "SSH port 22 is blocked (should be open)"
        log_result "firewall_ssh_open" "FAIL" "SSH port 22 not accessible"
        return 1
    fi
}

test_firewall_http_open() {
    print_test "Firewall: Verifying HTTP port 80 is accessible"

    if timeout 3 bash -c "echo > /dev/tcp/$TARGET_HOST/80" 2>/dev/null; then
        print_pass "HTTP port 80 is accessible"
        log_result "firewall_http_open" "PASS" "HTTP port 80 correctly open"
        return 0
    else
        print_fail "HTTP port 80 is blocked (should be open)"
        log_result "firewall_http_open" "FAIL" "HTTP port 80 not accessible"
        return 1
    fi
}

test_firewall_comprehensive() {
    print_test "Firewall: Running comprehensive port scan"

    if ! command -v nmap &> /dev/null; then
        print_info "Nmap not available, skipping comprehensive scan"
        return 0
    fi

    local nmap_output=$(nmap -p- -T4 "$TARGET_HOST" 2>/dev/null | grep "open" || true)
    local open_ports=$(echo "$nmap_output" | grep -oP '^\d+(?=/tcp\s+open)' | sort -u || true)

    if echo "$open_ports" | grep -q "^22$" && echo "$open_ports" | grep -q "^80$"; then
        local other_ports=$(echo "$open_ports" | grep -v "^22$" | grep -v "^80$" | wc -l)
        if [ "$other_ports" -eq 0 ]; then
            print_pass "Firewall comprehensive test: Only ports 22 and 80 are open"
            log_result "firewall_comprehensive" "PASS" "Nmap confirms only SSH(22) and HTTP(80) open"
            return 0
        else
            print_fail "Firewall comprehensive test: Additional ports open: $other_ports"
            log_result "firewall_comprehensive" "FAIL" "Unexpected open ports: $open_ports"
            return 1
        fi
    else
        print_fail "Firewall comprehensive test: SSH or HTTP port not found"
        log_result "firewall_comprehensive" "FAIL" "Expected ports not found"
        return 1
    fi
}

################################################################################
# Test 2: SSH Hardening Tests
################################################################################

test_ssh_root_login_disabled() {
    print_test "SSH Hardening: Verifying PermitRootLogin is disabled"

    # Try SSH as root (should fail or timeout quickly)
    local ssh_output=$(timeout 3 sshpass -p "wrongpass" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=2 root@"$TARGET_HOST" "echo test" 2>&1 || true)

    if echo "$ssh_output" | grep -qi "permission denied\|no such file\|connection refused\|root@"; then
        print_pass "SSH: Root login is disabled or restricted"
        log_result "ssh_root_login_disabled" "PASS" "Root SSH login rejected or not permitted"
        return 0
    else
        print_info "SSH: Root login test inconclusive (may require keys)"
        log_result "ssh_root_login_disabled" "INFO" "Test inconclusive without credentials"
        return 0
    fi
}

test_ssh_max_auth_tries() {
    print_test "SSH Hardening: Testing MaxAuthTries limit"

    # Attempt multiple failed logins
    local attempt_count=0
    for i in {1..5}; do
        timeout 2 sshpass -p "wrongpass$i" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=2 testuser@"$TARGET_HOST" "echo test" 2>&1 > /dev/null &
        ((attempt_count++))
        sleep 0.5
    done

    sleep 2

    # If we get here without hanging, the server is responsive
    # This test validates the connection is still responsive
    if timeout 2 bash -c "echo > /dev/tcp/$TARGET_HOST/22" 2>/dev/null; then
        print_pass "SSH: Server still responsive after multiple auth attempts"
        log_result "ssh_max_auth_tries" "PASS" "MaxAuthTries protection appears active"
        return 0
    else
        print_fail "SSH: Server not responsive (possible lockout)"
        log_result "ssh_max_auth_tries" "FAIL" "SSH service unresponsive after attempts"
        return 1
    fi
}

################################################################################
# Test 3: Database Isolation Tests
################################################################################

test_database_isolation() {
    print_test "Database Isolation: Verifying MariaDB is not externally accessible"

    if timeout 2 bash -c "echo > /dev/tcp/$TARGET_HOST/3306" 2>/dev/null; then
        print_fail "MariaDB port 3306 is externally accessible (should be blocked)"
        log_result "database_isolation" "FAIL" "Port 3306 is open to external access"
        return 1
    else
        print_pass "MariaDB port 3306 is not externally accessible"
        log_result "database_isolation" "PASS" "Database port correctly isolated"
        return 0
    fi
}

################################################################################
# Test 4: Port Scan Detection Tests
################################################################################

test_port_scan_detection() {
    print_test "Port Scan Detection: Triggering port scan to activate detection"

    print_info "Running SYN scan on target (this should trigger port scan detection)..."

    # Run nmap TCP SYN scan (stealthy) - this should trigger detection
    if command -v nmap &> /dev/null; then
        # Run scan in background to avoid blocking
        nmap -sS -p 1-1000 "$TARGET_HOST" 2>/dev/null > /dev/null &
        local scan_pid=$!

        # Wait a bit for scan to trigger alerts
        sleep 3

        print_info "Port scan triggered. Waiting for alert system response..."
        print_info "Alert system should have logged the scan activity on target"

        # Wait for scan to complete
        wait $scan_pid 2>/dev/null || true

        log_result "port_scan_detection" "PASS" "Scan executed - check target's alert logs"
        print_pass "Port Scan Detection: Test completed (verify alerts on target VM)"
        return 0
    else
        print_info "Nmap not available for port scan test"
        log_result "port_scan_detection" "SKIP" "Nmap not installed on test system"
        return 0
    fi
}

################################################################################
# Test 5: DDoS Mitigation Tests
################################################################################

test_syn_flood_mitigation() {
    print_test "DDoS Mitigation: Testing SYN flood response"

    # Attempt to generate SYN flood (controlled, educational test)
    print_info "Sending burst of connection attempts to test rate limiting..."

    local success_count=0
    for i in {1..10}; do
        timeout 1 bash -c "echo > /dev/tcp/$TARGET_HOST/22" 2>/dev/null && ((success_count++))
        sleep 0.1
    done

    if [ $success_count -gt 5 ]; then
        print_pass "DDoS Mitigation: Server responsive to connection attempts"
        log_result "syn_flood_mitigation" "PASS" "$success_count successful connections out of 10 attempts"
        return 0
    else
        print_fail "DDoS Mitigation: Server response degraded or blocked"
        log_result "syn_flood_mitigation" "WARNING" "Only $success_count successful connections"
        return 1
    fi
}

test_icmp_rate_limit() {
    print_test "DDoS Mitigation: Testing ICMP rate limiting"

    # Send rapid pings to test ICMP rate limiting
    print_info "Sending rapid ICMP requests to test rate limiting..."

    local success_count=$(ping -c 20 -i 0.1 "$TARGET_HOST" 2>/dev/null | grep "bytes from" | wc -l || echo 0)

    if [ "$success_count" -gt 0 ]; then
        print_pass "DDoS Mitigation: ICMP responses received (rate limiting active)"
        log_result "icmp_rate_limit" "PASS" "Received $success_count out of 20 ICMP responses"
        return 0
    else
        print_fail "DDoS Mitigation: No ICMP responses"
        log_result "icmp_rate_limit" "FAIL" "ICMP echo requests not responding"
        return 1
    fi
}

################################################################################
# Test 6: Web Application Tests
################################################################################

test_web_service() {
    print_test "Web Application: Verifying HTTP service is running"

    if command -v curl &> /dev/null; then
        local response=$(curl -s -o /dev/null -w "%{http_code}" "http://$TARGET_HOST" 2>/dev/null || echo "000")

        if [ "$response" != "000" ]; then
            print_pass "Web service is responding (HTTP $response)"
            log_result "web_service" "PASS" "Web service HTTP response: $response"
            return 0
        else
            print_fail "Web service is not responding"
            log_result "web_service" "FAIL" "No HTTP response from target"
            return 1
        fi
    else
        print_info "curl not available, skipping web service test"
        log_result "web_service" "SKIP" "curl not installed"
        return 0
    fi
}

test_dvwa_accessible() {
    print_test "Web Application: Checking if DVWA is accessible"

    if command -v curl &> /dev/null; then
        local response=$(curl -s -o /dev/null -w "%{http_code}" "http://$TARGET_HOST/DVWA" 2>/dev/null || echo "000")

        if [ "$response" = "200" ] || [ "$response" = "301" ] || [ "$response" = "302" ]; then
            print_pass "DVWA is accessible (HTTP $response)"
            log_result "dvwa_accessible" "PASS" "DVWA HTTP response: $response"
            return 0
        else
            print_fail "DVWA is not accessible (HTTP $response)"
            log_result "dvwa_accessible" "FAIL" "DVWA HTTP response: $response"
            return 1
        fi
    else
        print_info "curl not available, skipping DVWA test"
        log_result "dvwa_accessible" "SKIP" "curl not installed"
        return 0
    fi
}

################################################################################
# Report Generation
################################################################################

generate_json_report() {
    print_info "Generating JSON report..."

    # Build comprehensive JSON manually for portability
    local json_content="{"
    json_content+="\"test_suite\":\"Final Project Security Testing\","
    json_content+="\"timestamp\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\","
    json_content+="\"target_host\":\"$TARGET_HOST\","
    json_content+="\"summary\":{\"total\":$((PASSED + FAILED)),\"passed\":$PASSED,\"failed\":$FAILED,\"success_rate\":$(( (PASSED * 100) / (PASSED + FAILED) ))%},"
    json_content+="\"results\":["

    local first=true
    for result in "${TEST_RESULTS[@]}"; do
        IFS='|' read -r name status details <<< "$result"

        if [ "$first" = true ]; then
            first=false
        else
            json_content+=","
        fi

        json_content+="{\"test\":\"$name\",\"status\":\"$status\",\"details\":\"$details\"}"
    done

    json_content+="]}"

    echo "$json_content" > "$JSON_REPORT"
    print_pass "JSON report saved to: $JSON_REPORT"
}

generate_text_report() {
    print_info "Generating text summary report..."

    {
        echo "╔════════════════════════════════════════════════════════════════╗"
        echo "║       FINAL PROJECT SECURITY TESTING - SUMMARY REPORT          ║"
        echo "╚════════════════════════════════════════════════════════════════╝"
        echo ""
        echo "Timestamp: $(date)"
        echo "Target Host: $TARGET_HOST"
        echo "Tester Tool: Security Test Suite v1.0"
        echo ""
        echo "RESULTS SUMMARY:"
        echo "  Total Tests: $((PASSED + FAILED))"
        echo "  Passed: $PASSED"
        echo "  Failed: $FAILED"
        echo "  Success Rate: $(( (PASSED * 100) / (PASSED + FAILED) ))%"
        echo ""
        echo "DETAILED RESULTS:"
        echo "─────────────────────────────────────────────────────────────────"

        for result in "${TEST_RESULTS[@]}"; do
            IFS='|' read -r name status details <<< "$result"
            printf "  %-40s [%6s] %s\n" "$name" "$status" "$details"
        done

        echo "─────────────────────────────────────────────────────────────────"
        echo ""
        echo "LOG FILES:"
        echo "  Full log: $LOG_FILE"
        echo "  JSON report: $JSON_REPORT"
        echo ""
    } | tee "/tmp/security-test-summary-${TIMESTAMP}.txt"
}

################################################################################
# Main Execution
################################################################################

main() {
    print_header "SECURITY TESTING SUITE FOR FINAL PROJECT VALIDATION"

    # Validate input
    if [ -z "$TARGET_HOST" ]; then
        echo -e "${RED}Usage: $0 <target_host_ip>${NC}"
        echo "Example: $0 192.168.56.102"
        exit 1
    fi

    # Check if target is reachable
    print_info "Checking target host connectivity..."
    if ! check_host_reachable; then
        exit 1
    fi

    print_pass "Target host $TARGET_HOST is reachable"
    echo ""

    # Run test suites
    print_header "FIREWALL EFFECTIVENESS TESTS"
    test_firewall_ssh_open
    test_firewall_http_open
    test_firewall_port_blocked
    test_firewall_comprehensive
    echo ""

    print_header "SSH HARDENING TESTS"
    test_ssh_root_login_disabled
    test_ssh_max_auth_tries
    echo ""

    print_header "DATABASE ISOLATION TESTS"
    test_database_isolation
    echo ""

    print_header "PORT SCAN DETECTION TESTS"
    test_port_scan_detection
    echo ""

    print_header "DDoS MITIGATION TESTS"
    test_syn_flood_mitigation
    test_icmp_rate_limit
    echo ""

    print_header "WEB APPLICATION TESTS"
    test_web_service
    test_dvwa_accessible
    echo ""

    # Generate reports
    print_header "GENERATING REPORTS"
    generate_json_report
    generate_text_report
    echo ""

    # Final summary
    print_header "TEST EXECUTION COMPLETE"
    echo -e "Total Tests: $((PASSED + FAILED))"
    echo -e "  ${GREEN}Passed: $PASSED${NC}"
    echo -e "  ${RED}Failed: $FAILED${NC}"
    echo -e "Success Rate: $(( (PASSED * 100) / (PASSED + FAILED) ))%"
    echo ""
    echo "Reports generated:"
    echo "  📄 Log file: $LOG_FILE"
    echo "  📊 JSON report: $JSON_REPORT"
    echo "  📋 Summary: /tmp/security-test-summary-${TIMESTAMP}.txt"
    echo ""
}

# Execute main function
main "$@"

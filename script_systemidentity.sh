#!/bin/bash
# Script 1: System Identity Report
# Author: Prashant Bajiya | Course: Open Source Software
# Date: March 2026
# Description: Displays system information for Open Source Audit project

# Variables - Student Information
STUDENT_NAME="Prashant Bajiya"          # Student name
STUDENT_REGISTRATION="24BAI10878"        # Registration number
SOFTWARE_CHOICE="VLC Media Player"       # Chosen open-source software
COURSE_NAME="Open Source Software"       # Course title

# Variables - System Information
KERNEL_VERSION=$(uname -r)               # Linux kernel version
DISTRO_INFO=$(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)  # Distribution name
CURRENT_USER=$(whoami)                   # Logged-in username
HOME_DIRECTORY=$HOME                     # User's home directory path
SYSTEM_UPTIME=$(uptime -p)               # Human-readable uptime
CURRENT_DATE=$(date '+%A, %d %B %Y %H:%M:%S %Z')  # Full date and time
OS_LICENSE="GPL v2"                      # Linux kernel license

# Header
echo "============================================================"
echo "          THE OPEN SOURCE AUDIT - SYSTEM REPORT"
echo "============================================================"
echo ""

# Student Information
echo "STUDENT INFORMATION"
echo "-------------------"
echo "Name:           $STUDENT_NAME"
echo "Registration Number:    $STUDENT_REGISTRATION"
echo "Course:         $COURSE_NAME"
echo "Chosen Software: $SOFTWARE_CHOICE"
echo ""

# System Information
echo "SYSTEM INFORMATION"
echo "------------------"
echo "Linux Distribution:  $DISTRO_INFO"
echo "Kernel Version:      $KERNEL_VERSION"
echo "Operating System License: $OS_LICENSE"
echo ""

# User Information
echo "USER INFORMATION"
echo "----------------"
echo "Current User:        $CURRENT_USER"
echo "Home Directory:      $HOME_DIRECTORY"
echo "System Uptime:       $SYSTEM_UPTIME"
echo "Report Generated:    $CURRENT_DATE"
echo ""

# Open Source Context
echo "OPEN SOURCE CONTEXT"
echo "-------------------"
echo "This system runs $DISTRO_INFO, an open-source operating system"
echo "distributed under the $OS_LICENSE license. This provides the"
echo "foundation for running and analyzing $SOFTWARE_CHOICE."
echo ""
echo "The four freedoms of free software apply to this system:"
echo "  0: Run the program for any purpose"
echo "  1: Study how the program works and modify it"
echo "  2: Redistribute copies"
echo "  3: Distribute modified versions"
echo ""

# Footer
echo "============================================================"
echo "          End of System Report"
echo "============================================================"

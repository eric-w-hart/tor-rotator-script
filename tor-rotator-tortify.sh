######  #####  ######    ######  #####  #######  #####  #######  #####  ###### 
   #    #     # #     #   #     # #     #   #    #     #   #    #     # #    # 
   #    #     # ######    ######  #     #   #    #######   #    #     # ###### 
   #    #     # #   #     #   #   #     #   #    #     #   #    #     # #   #  
   #     #####  #    #    #    #   #####    #    #     #   #     #####  #    # 

####
### NOT TO BE USED FOR MALICIOUS PURPOSES
### Tested on Ubuntu 24.04. 
###

## Check if Tor is installed
echo -e "Checking if Tor is installed...\n"
TOR="/etc/init.d/tor"

if [ -f "$TOR" ]; then
    echo -e "Tor is Installed!\n"
    echo -e "Starting Tor :-)\n"
    sudo service tor start
    if [ $? -ne 0 ]; then
        echo -e "Error: Failed to start Tor. Check logs: sudo tail -f /var/log/tor/log\n"
        exit 1
    fi
else
    echo -e "Tor is not installed! Run: sudo apt-get update && sudo apt-get install tor\n"
    exit 1
fi

## Check if Proxychains is installed
echo -e "Checking if Proxychains is installed...\n"
PC="/etc/proxychains.conf"

if [ -f "$PC" ]; then
    echo -e "Proxychains is Installed!\n"
else
    echo -e "Proxychains is not installed! Run: sudo apt-get update && sudo apt-get install proxychains\n"
    exit 1
fi

## Verify torify is installed
echo -e "Checking if torify is installed...\n"
if command -v torify >/dev/null 2>&1; then
    echo -e "torify is Installed!\n"
else
    echo -e "torify is not installed! Reinstall Tor: sudo apt-get install --reinstall tor\n"
    exit 1
fi

## Set timeout to restart Tor to change IP in seconds
echo -e "Please enter how many seconds you want to grab a new IP: \c"
read TIME

if [ "$TIME" -lt "30" ]; then
    echo -e "WARN: Less than 30 seconds is not suggested due to timeout errors!\n"
    echo -e "We will do it anyway. If you have issues, restart script\n"
else
    echo -e "Setting up timer, standby...\n"
fi

function control_c {
    echo -e "\nGoodbye - Happy Hacking!\n"
    sudo service tor stop
    echo -e "Tor has been stopped. You are no longer proxied!\n"
    exit $?
}

## Capture SIGINT (Ctrl-C) and exit cleanly
trap control_c SIGINT

for (( ; ; )); do
    sleep "$TIME"
    sudo service tor restart
    if [ $? -ne 0 ]; then
        echo -e "Error: Failed to restart Tor. Check logs: sudo tail -f /var/log/tor/log\n"
        exit 1
    fi
    sleep 10  # Wait for Tor circuit to stabilize
    echo -e "$TIME Seconds until next IP Change\n"
    echo -e "Checking Tor status:"
    proxychains curl --connect-timeout 30 https://check.torproject.org | grep -i "Tor"
    if [ $? -ne 0 ]; then
        echo -e "Error: check.torproject.org does not confirm Tor usage. Check logs: sudo tail -f /var/log/tor/log\n"
    fi
    echo -e "Testing DNS resolution:"
    proxychains dig icanhazip.com
    if [ $? -ne 0 ]; then
        echo -e "Error: DNS resolution failed for icanhazip.com. Trying torify...\n"
        torify dig icanhazip.com
    fi
    echo -e "Current IP:"
    proxychains curl --connect-timeout 30 https://icanhazip.com
    if [ $? -ne 0 ]; then
        echo -e "Error: Failed to fetch IP from icanhazip.com. Check Tor/Proxychains config.\n"
    fi
    echo -e "\n"
done
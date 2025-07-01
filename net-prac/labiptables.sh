#!/bin/bash
echo "start setting up iptables+fail2ban"
echo "install iptables and fail2ban"
if rpm -q fail2ban &> /dev/null;then
    echo "already installed"
else 
    dnf -y install git python3-pip python3
    git clone https://github.com/fail2ban/fail2ban.git
    cd fail2ban
    python3 setup.py install
fi 
if rpm -q iptable-nft-service &> /dev/null;then
    echo "already installed"
else
    dnf -y install iptables-nft-service
fi


echo "clean rules of iptables"
iptables -F
iptables -X
iptables -Z

echo "create dafults"
iptables -P INPUT DROP
iptables -P OUTPUT ACCEPT
iptables -P FORWARD ACCEPT

echo "allow ssh ban ping my host"
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -p tcp --dport 22 -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -j DROP

iptables -A INPUT -j LOG --log-prefix "iptables-dropped: " --log-level 4

iptables-save > /etc/sysconfig/iptables

echo "start fail2band"
systemctl enable --now fail2ban
echo "fail2band statu"
fail2ban-client status sshd

echo "finish"


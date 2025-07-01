#!/bin/bash\

cp /var/log/messages /backup/log/messages-$(date +\%F).log

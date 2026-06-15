Task 1
Command: grep -Ec '^[^#]' firewall.log

Result: 100000

The ^ anchors to the start of the line, and [^#] matches any character except # to skip the four header lines. The -Ec flags then count all the remaining firewall event rows.
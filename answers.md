Task 1
Command: grep -Ec '^[^#]' firewall.log

Result: 100000

The ^ anchors to the start of the line, and [^#] matches any character except # to skip the four header lines. The -Ec flags then count all the remaining firewall event rows.
Task 2
Command: grep -Ec ' (DROP|REJECT) ' firewall.log

Result: 60156

The (DROP|REJECT) group uses alternation to match either action, while the surrounding spaces ensure it only matches the specific action field, avoiding false matches elsewhere in the line. The -Ec flags count the total occurrences.
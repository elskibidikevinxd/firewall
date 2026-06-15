Task 1
Command: grep -Ec '^[^#]' firewall.log

Result: 100000

The ^ anchors to the start of the line, and [^#] matches any character except # to skip the four header lines. The -Ec flags then count all the remaining firewall event rows.

Task 2
Command: grep -Ec ' (DROP|REJECT) ' firewall.log

Result: 60156

The (DROP|REJECT) group uses alternation to match either action, while the surrounding spaces ensure it only matches the specific action field, avoiding false matches elsewhere in the line. The -Ec flags count the total occurrences.

Task 3
Command: grep -Ec ' 11.[0-9]+.' firewall.log

Result: 33217

The expression 11\. escapes the dot to match the literal "11." prefix in the source IP address instead of treating it as a regex wildcard. The -Ec flags then count all matching lines.

Task 4
Command: grep -Ec '[0-9]{7}$' firewall.log

Result: 2343

The [0-9]{7} expression matches exactly seven consecutive digits, while the $ anchor ensures they appear at the very end of the line, isolating the size field. The -Ec flags count these matches.

Task 5
Command: sed -En 's/^([0-9-]+) [0-9:]+ ([A-Z]+) ([A-Z]+).*/\1 \2 \3/p' firewall.log | head -5

Result: 2018-05-25 FORWARD TCP 2018-02-22 FORWARD UDP 2018-03-20 REJECT UDP 2018-11-08 REJECT TCP 2018-07-24 REJECT TCP

Capture groups extract the date, action, and protocol fields, which are then rebuilt into a new string using the backreferences \1, \2, and \3. The head -5 command limits the output to the first five rows.

Task 6
Command: grep -Ec ' ACCEPT TCP .* 80 [0-9]+$' firewall.log

Result: 93

The regex filters lines with the "ACCEPT" action and "TCP" protocol. It uses .* to skip middle fields, matches destination port "80", and ensures the line ends with a numeric size field via [0-9]+$. The -Ec flags count the total results.

Task 7
Command: grep -Ec '^[0-9-]+ 0[0-2]:' firewall.log

Result: 13138

The regex uses ^ to anchor the match at the start of the line, matches the date field, and uses 0[0-2]: to isolate hours 00, 01, or 02. The -Ec flags then count all matching lines.

Bonus
Regex: ^[^ ]{1,}$

The ^ and $ anchors ensure the pattern validates the entire line. The [^ ]{1,} expression matches one or more consecutive non-space characters, meaning any line with a space will fail the match.
#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/splitting-the-field
# d:\tools\gawk -f splitting_the_field.awk baseball_positions.csv | d:\tools\sort -n -k 2
# Answer is 222

#SS 85
#C 106
#1B 114
#2B 125
#3B 127
#DH 134
#RP 222  <-- Answer
#SP 227
#OF 294

BEGIN {
		FS=",";
		nrows = 0	
		delete position;
	  }
	  
/Name/ {
		next;
		}

     		
$3~/\//	{
			nrows++;
			n = split($3, tmp_arr, "/");
			for (i=n;i>=1;i--) {
				player_position = tmp_arr[i];
#				print player_position;
				position[player_position]++;
			}	
			next;	
		}	
		
		{
			nrows++;
#			print $3;
			position[$3]++
		}

END {
		#print "Processed " nrows " rows of data"
		for (i in position)	
			print i " " position[i]
	}
	
	
#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/time-shift
# d:\tools\bin\gawk -f time_shift.awk tickets.csv | d:\tools\sort -nr -k2
# answer is 10
#-Hour----------Tickets--- 
#10              3985   <---- Answer is 10th hour with most ticket
#09              3587
#11              3572
#12              2607
#08              2594
#
# Use GAWK 4.0 or later, will use the following functions:
#     Time format to UNIX Epoch : mktime(\"2016 02 26 00 00 00\")  --> 1456416000
#        24 hours is equivalent to 86400 Unix Epoch
#		  1 hour is equivalent to   3600 Unix Epoch
#     UNIX EPOCH to Time Format : {print strftime(\"%Y-%M-%d \",1456416000)}
#

function calculate_unix_time(yyyy_mm_dd_string) {
    gsub(/[-]/," ",yyyy_mm_dd_string);
    time_epoch = mktime(yyyy_mm_dd_string " 00 00 00");
    return time_epoch;
}


BEGIN {
		FS=",";
		
		user_file = "users.csv"
		while (getline < user_file) {
			user_id = $1;
			country = $2;
			
			j = match($0,/(GMT [0-9\+\-]+:[0-9]+)/,arr);
			if (j>0) t_zone = arr[1];
			
			n = match($0,/GMT ([0-9\+\-]+):[0-9]+/,arr);				   
			if (n>0) t_diff = arr[1] * 1.0;
			
			#m = match($0,/\—(.+)/,arr);				
			#if (m>0) {
			#	gsub(/"/,"",arr[1]);
			#	#print  "Zone Countries : " arr[1];
				
			if (j>0) {	
				if (!(user in user_zone)) {
					user_zone[user_id] = t_zone;
					user_country[user_id] = country;
				}
				if (!(t_zone in time_diff_per_zone))	time_diff_per_zone[t_zone] = t_diff;	
				
				#print user_id "," country "," t_zone "," t_diff;
			}	
				
		}	
	  }
	  
$3~/T/ {
		 #print $3;
		 user_id = $2;
		 timedate = $3;
		 gsub(/[-T:]/, " ", timedate);
		 gmt_epochdate = mktime(timedate);
		 local_epochdate = gmt_epochdate + time_diff_per_zone[user_zone[user_id]]*3600;
		 #print timedate ":" gmt_epochdate ":" user_zone[user_id] "\t" strftime("%Y-%M-%dT%H:%M:%S",local_epochdate) "\t"  strftime("%H",local_epochdate)
		 local_hour = strftime("%H",local_epochdate);
		 ticket_per_hour[local_hour]++;
		 ticket_per_user[user_id]++;
		 #print user_id "\t" local_hour;
	   }	
	   
	   END {
				#print "--Hour--------Tickets---"
				for (i in ticket_per_hour) print i "\t\t" ticket_per_hour[i];
	   
		   } 
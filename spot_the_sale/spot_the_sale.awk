#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/spot-the-sale
# d:\tools\gawk.exe -f spot_the_sale.awk orders.csv
# answer is 1916
#
#-- Promo ------ Count ----
#Promo None      1916   <--- Answer
#Promo NY_2024   18
#Promo BF_2023   7
#Promo NY_2025   19
#Promo BF_2024   15
#Promo SC_2025   44
#Promo SB_2024   46

# will use the following functions:
#     Time format to UNIX Epoch : mktime(\"2016 02 26 00 00 00\")  --> 1456416000
#        24 hours is equivalent to 86400 Unix Epoch
#     UNIX EPOCH to Time Format : {print strftime(\"%Y-%M-%d \",1456416000)}
#


function calculate_unix_time(yyyy_mm_dd_string) {
    gsub(/[-:]/," ",yyyy_mm_dd_string);
    #print yyyy_mm_dd_string;	
    time_epoch = mktime(yyyy_mm_dd_string " 00 00 00");
    #print time_epoch;	
    return time_epoch;
}

BEGIN {
		FS=",";
		promo_count = 0;
		
		user_file = "promotions.csv"
		while (getline < user_file) {
			if ($3~/[0-9]/) { 
				start_sale_epoch = calculate_unix_time($3);
				end_sale_epoch   = calculate_unix_time($4);
				promo_start[$1] = start_sale_epoch;
				promo_end[$1] = end_sale_epoch;
				promo_count++;
				print $1 "\t" start_sale_epoch "\t" end_sale_epoch;
			}	
		}	
	  }		
	  

function find_promo_id(order_time_epoch) {
	for (i in promo_start)
		if ((order_time_epoch >= promo_start[i]) && (order_time_epoch <= promo_end[i])) return i;
	return "";	
}	  
	  
$1~/[0-9]/ {
				promo_id = find_promo_id(calculate_unix_time($2));
				print $1 "\t" $2 "\t" $3 "\t" promo_id;
				promo_tally[promo_id]++;
		   }
		   
		   
END {
		print "-- Promo ------ Count ----";
		for (i in promo_tally) 
			if (i == "") print "Promo None"  "\t" promo_tally[i]
			else print "Promo " i  "\t" promo_tally[i];  
	}
		   
				
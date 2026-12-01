#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/booking-breakdown
# d:\tools\gawk -f booking_breakdown.awk hotel_bookings.csv | d:\tools\gawk -F, "$1~/2016-07/{print $0; occupancy = occupancy+$2; numdays = numdays+1} END {print occupancy/(numdays*200)}"
#
# answer is 0.885645 --> 88.5645%  --> 88
#
#
# will use the following functions
# Time format to UNIX Epoch : mktime(\"2016 02 26 00 00 00\")  --> 1456416000
# 24 hours is equivalent to 86400 Unix Epoch
# UNIX EPOCH to Time Format : {print strftime(\"%Y-%M-%d \",1456416000)}

BEGIN {
		FS=",";
		delete booking_date;
      }

$6~/1/ {
         next;
       }

$6~/cancelled/  {
                  next;
				}	

	   {	
	     checkin_date = $4;
		 gsub(/[-]/," ",checkin_date); 
		 start_epoch = mktime(checkin_date " 00 00 00");

		 checkout_date = $5
		 gsub(/[-]/," ",checkout_date); 
		 end_epoch   = mktime(checkout_date " 00 00 00");
		 
		 num_days = (end_epoch - start_epoch) / 86400;
		 #print start_epoch ":" end_epoch ":" num_days;
		 
		 i = num_days;
		 date_epoch = start_epoch;
		 while (i>0) {
			if (!(date_epoch in booking_date)) booking_date[date_epoch] = 1;
				else booking_date[date_epoch] = booking_date[date_epoch] + 1; ;	
			date_epoch = date_epoch + 86400;	
			i--;	
		 }
	   } 
	   
	   
END {
		#print "-------------------------------------";
		for (i in booking_date) {
			iso_date = strftime("%Y-%m-%d",i)
			printf("%10s,%3d,%3.1f\n",iso_date,booking_date[i],(booking_date[i]*100)/200.0);
		}
	}	
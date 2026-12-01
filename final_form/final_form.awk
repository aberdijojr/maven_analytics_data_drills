#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/final-form
# d:\tools\gawk -f final_form.awk employee_satisfaction_survey.csv 
# answer is 19
# --Rating Summary--
# 4	83
# 5	89
# 1	19   <- answer
# 2	34
# 3	52


# will use the following functions:
#     Time format to UNIX Epoch : mktime(\"2016 02 26 00 00 00\")  --> 1456416000
#        24 hours is equivalent to 86400 Unix Epoch
#     UNIX EPOCH to Time Format : {print strftime(\"%Y-%M-%d \",1456416000)}

function calculate_unix_time(yyyy_mm_dd_hh_mm_ss_string) {
    gsub(/[-:]/," ",yyyy_mm_dd_hh_mm_ss_string);
    #print yyyy_mm_dd_hh_mm_ss_string;	
    time_epoch = mktime(yyyy_mm_dd_hh_mm_ss_string);
    #print time_epoch;	
    return time_epoch;
}


BEGIN {
	FS=",";
	delete timestamp_response;
	delete satisfaction_rating;
	delete satisfaction_summary;
	unique_response = 0;
      }	

/Timestamp/ {
	 next;
      }


      {
	
	tmp_rtime = calculate_unix_time($1);
	if ($2 in satisfaction_rating) {
	   if (rt_time >= timestamp_response[$2]) {
		satisfaction_rating[$2] = $3;
		timestamp_response[$2]  = rt_time;
		print $2 ": Changed"
	   }
	} else {
           satisfaction_rating[$2] = $3;
	   timestamp_response[$2]  = rt_time;
	   unique_response++;
	   print "Unique Response :" unique_response;
	}
		   

      }

END  {
        for (name in satisfaction_rating) satisfaction_summary[satisfaction_rating[name]]++;
	
	print "--Rating Summary--";
	for (rating in satisfaction_summary) print rating "  " satisfaction_summary[rating];
     }	  	 	
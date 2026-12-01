#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/streak-leaderboard
# d:\tools\gawk -F, -f streak_leaderboard.awk LessonStreaks.csv |  d:\tools\sort -n
# answer is 120
#
# 96      final streak    Helen Melon
# 120     final streak    Chuck Butternut <- Answer
# 121     final streak    Tom Parmesan
# 151     final streak    Stan Pancake

# will use the following functions:
#     Time format to UNIX Epoch : mktime(\"2016 02 26 00 00 00\")  --> 1456416000
#        24 hours is equivalent to 86400 Unix Epoch
#     UNIX EPOCH to Time Format : {print strftime(\"%Y-%M-%d \",1456416000)}
#
# Caveat - the 1st day of streak is always counted as 1, possible to have a streak of 1 (start and end at 2025-09-28)

function calculate_unix_time(yyyy_mm_dd_string) {
    gsub(/[-:]/," ",yyyy_mm_dd_string);
    #print yyyy_mm_dd_string;	
    time_epoch = mktime(yyyy_mm_dd_string " 00 00 00");
    #print time_epoch;	
    return time_epoch;
}


BEGIN {
	FS=",";
	delete start_streak;
	delete current_date;
	delete steak_count;
	end_streak_date = calculate_unix_time("2025-09-28");
      }	

/user_id/ {
	 next;
      }


      {
	current_lesson_date = calculate_unix_time($3);
	#print $5 ":" current_lesson_date;

	if ($5 in start_streak) {
		if ((current_lesson_date - current_date[$5]) == 86400) {
			current_date[$5] = current_lesson_date;
	        	streak_count[$5]++;
			#print "continue streak:          " streak_count[$5] " " $3;
			if (current_lesson_date == end_streak_date) {
				print streak_count[$5] "\t" "final streak\t"  $5;
				streak_count[$5] = -1;	
				next;
			}
		} else if ((current_lesson_date - current_date[$5])> 86400) {
	   		start_streak[$5] = current_lesson_date;
	   		current_date[$5] = current_lesson_date;
	   		streak_count[$5] = 1;			
			#print "start streak: " $3;	
		}
	}
	else {
	   start_streak[$5] = current_lesson_date;
	   current_date[$5] = current_lesson_date;
	   streak_count[$5] = 1;
	   #print "start streak: " $3;	   
        } 
      }

END  {
     }	  	 	
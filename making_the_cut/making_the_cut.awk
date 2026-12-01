#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/making-the-cut
# d:\tools\gawk.exe -f making_the_cut.awk marathon-data.csv
# answers is 2
#
# Complete Output:
# Total runners: 37250
# Sub 3:00            965   2.59  <--- Answer
# 6:00+              4724  12.68
# 3:00 - 3:30         188   0.50
# 3:30 - 4:00        7729  20.75
# 4:00 - 4:30         530   1.42
# 4:30 - 5:00       12610  33.85
# 5:00 - 5:30         705   1.89
# 5:30 - 6:00        9799  26.31


BEGIN {
		FS="(,|:)";
		delete time_band;
		total_runners = 0;
      }

NF < 6 {
		next;
	}

$6 < 3	{
		id_tag = "Sub 3:00";
	   	time_band[id_tag] = time_band[id_tag]+1;
		total_runners++;
		next;
        }

$6 == 3 {
#		print $6 "-" $7 "-" $8;
		time_min_sec = $7*1000 + $8;
		if (time_min_sec < 3000) {
			id_tag = "3:00 - 3:30";
		   	time_band[id_tag] = time_band[id_tag]+1;			
		} else {
			id_tag = "3:30 - 4:00";
		   	time_band[id_tag] = time_band[id_tag]+1;
		}
		total_runners++;	
		next;
	}

$6 == 4 {
#		print $6 "-" $7 "-" $8;
		time_min_sec = $7*1000 + $8;
		if (time_min_sec < 3000) {
			id_tag = "4:00 - 4:30";
		   	time_band[id_tag] = time_band[id_tag]+1;			
		} else {
			id_tag = "4:30 - 5:00";
		   	time_band[id_tag] = time_band[id_tag]+1;
		}	
		total_runners++;
		next;
	}

$6 == 5 {
#		print $6 "-" $7 "-" $8;
		time_min_sec = $7*1000 + $8;
		if (time_min_sec < 3000) {
			id_tag = "5:00 - 5:30";
		   	time_band[id_tag] = time_band[id_tag]+1;			
		} else {
			id_tag = "5:30 - 6:00";
		   	time_band[id_tag] = time_band[id_tag]+1;
		}
		total_runners++;	
		next;
	}


$6 >= 6 {
		id_tag = "6:00+";
	   	time_band[id_tag] = time_band[id_tag]+1;
		total_runners++;
		next;
	}


END	{
		print "Total runners: " total_runners;
		id_tag = "Sub 3:00";
		printf("%-12s %10d %6.2f\n",id_tag,time_band[id_tag], (time_band[id_tag]/total_runners)*100 );
		id_tag = "6:00+";		
		printf("%-12s %10d %6.2f\n",id_tag,time_band[id_tag], (time_band[id_tag]/total_runners)*100 );
		id_tag = "3:00 - 3:30";
		printf("%-12s %10d %6.2f\n",id_tag,time_band[id_tag], (time_band[id_tag]/total_runners)*100 );
		id_tag = "3:30 - 4:00";
		printf("%-12s %10d %6.2f\n",id_tag,time_band[id_tag], (time_band[id_tag]/total_runners)*100 );
		id_tag = "4:00 - 4:30";
		printf("%-12s %10d %6.2f\n",id_tag,time_band[id_tag], (time_band[id_tag]/total_runners)*100 );
		id_tag = "4:30 - 5:00";
		printf("%-12s %10d %6.2f\n",id_tag,time_band[id_tag], (time_band[id_tag]/total_runners)*100 );
		id_tag = "5:00 - 5:30";
		printf("%-12s %10d %6.2f\n",id_tag,time_band[id_tag], (time_band[id_tag]/total_runners)*100 );
		id_tag = "5:30 - 6:00";
		printf("%-12s %10d %6.2f\n",id_tag,time_band[id_tag], (time_band[id_tag]/total_runners)*100 );

	}
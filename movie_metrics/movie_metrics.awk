#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/movie-metrics
#
# d:\tools\gawk.exe -f movie_metrics.awk activity.csv | d:\tools\grep "Fight Club" | d:\tools\gawk -F: $6~/Fight/ | d:\tools\wc -l
# Answer is 3
#
#4:2023-07-27:2023-07-27:Fight Club:2025-05-09:Avengers: Endgame:34:9
#18:2024-10-01:2024-10-01:Fight Club:2025-05-16:Fight Club:28:7               <-- Met Criteria   
#20:2024-11-23:2024-11-27:Luca:2025-05-02:Fight Club:19:15					  <-- Met Criteria	  	
#2:2023-06-15:2023-06-22:The Shawshank Redemption:2025-05-01:Fight Club:12:3  <-- Met Criteria

BEGIN {
		FS=",";
		
		delete created_date;
		
        user_file = "users.csv"
		
		while (getline < user_file) {
			if ($1 ~ /[1234567890]/) created_date[$1] = $2; 				   
		}
						
		delete finished_movie;
		delete unfinished_movie;
		delete first_date;
		delete first_movie;
		delete last_date;
		delete last_movie;
	  }
	  
/user_id/ {
		next;
		}
		

NF == 5 {   
			
			if ($5 == 1) {
				finished_movie[$2]++;
				if (!($2 in first_date)) {
					first_date[$2] = $3;
					first_movie[$2] = $4;
				}
				last_date[$2] = $3;
				last_movie[$2] = $4;
			}	
			else if ($5 == 0) unfinished_movie[$2]++;
		}			
			

END {	
		for (i in created_date) {
			print i ":" created_date[i] ":" first_date[i] ":" first_movie[i] ":" last_date[i] ":" last_movie[i] ":" finished_movie[i] ":" unfinished_movie[i];
		}	
			
	}
	
	
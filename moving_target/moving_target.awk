#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/moving-target
# d:\tools\bin\gawk -f moving_target.awk mobile_game_dau.csv
# Requires Gawk 4+ for the regex to work properly
#
# Answer is 3
#
# 2023 1907946    61546.6
# 2023 1824030    65143.9
# 2023 1978359    63818.0
# 2023 2009820    66994.0    66678.0 Yes
# 2023 1973467    63660.2    68584.6
# 2023 2000011    66667.0    68065.3
# 2023 2206454    71175.9    69062.4 Yes
# 2023 2335890    75351.3    70526.1 Yes
# 2023 2273997    75799.9    74618.0 Yes
# 2023 2434457    78530.9    77814.5 Yes
# 2023 2511092    83703.1    80388.7 Yes
# 2023 2890710    93248.7    83311.8 Yes
# 2024 2705766    87282.8    89418.9
# 2024 2510077    86554.4    92482.1
# 2024 2877584    92825.3    93480.1
# 2024 2782784    92759.5    93331.9
# 2024 2931395    94561.1    95248.7
# 2024 2751412    91713.7    98051.1
# 2024 2802274    90395.9    97662.0
# 2024 2664044    85936.9    96834.8
# 2024 2536438    84547.9    93816.3
# 2024 2665375    85979.8    91308.3
# 2024 2611186    87039.5    89762.6
# 2024 3033211    97845.5    90148.6 Yes
# 2025 2796657    90214.7    94802.7
# 2025 2579466    92123.8    96284.9
# 2025 2693448    86885.4    98064.4
# 2025 2690457    89681.9    94228.4
# 2025 2838329    91559.0    94041.9
# 2025 2837765    94592.2    93844.2 Yes  <-- Met
# 2025 2717527    87662.2    96541.6
# 2025 2907209    93780.9    95834.7
# 2025 2720587    90686.2    96612.3
# 2025 2881979    92967.1    95245.3
# 2025 3088436   102947.9    97102.0 Yes   <-- Met
# 2025 3202140   103294.8   100310.4 Yes   <-- Met
#


BEGIN {
		FS=","
		calendar_month = 0
		current_month_count = 0
		date_regex = "^([0-9]{4})-(..)-(..)$"
      }
	  
NR == 1 {
			#skip the data labels
			next;
		}

		{
			j = match($1,date_regex,capture);
            if (j>0) {               
                input_year  = int(capture[1]);
                input_month = int(capture[2]);
                input_day   = int(capture[3]);
                #printf("%s,%s,%s --- \n",input_year,input_month,input_day)
				
				data_label = input_year "-" input_month
								
				if (!(calendar_month == input_month)) {
					if (current_month_count >= 1) {
						# compute average
						# print ">>> " current_days
						dau[current_month_count][3] = dau[current_month_count][2] / current_days						
					}						
					current_month_count += 1 
					# reset counters
					calendar_month = input_month
					current_days = 0
					
				}
				current_days += 1
				dau[current_month_count][1]  = data_label
				dau[current_month_count][2] += $2
			}	
			
		}

		
END 	{	
			# compute average for last record
			# print "== " current_days
			
			dau[current_month_count][3] = dau[current_month_count][2] / current_days
			moving_dau_total = 0.0
			
			for (i=1;i<=current_month_count; i++) {		
				if (i<=3) {
					printf("%10d %2d %10.1f \n",dau[i][1], dau[i][2], dau[i][3])
					moving_dau_total += dau[i][3]
				} else {
					target = (moving_dau_total/3.0) * 1.05
					printf("%10d %2d %10.1f %10.1f ",dau[i][1], dau[i][2], dau[i][3], target)
					if (dau[i][3] > target)
						print "Yes"
					else
						print ""
					moving_dau_total += (dau[i][3] - dau[i-3][3])	
				}
					
			}
		}		
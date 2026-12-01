#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/turning-bullish
# d:\tools\gawk.exe -f turning_bullish.awk SPY_close_price_5Y.csv
# 
# my answer is 617.65
#
# Data Row ----------------- Golden Cross Event
# 567,2023-02-02,416.78,394.350,394.250,0.100
# 1170,2025-07-01,617.65,583.098,582.042,1.056   <-- Answer Most Recent Golden Cross Event


function compute_moving_average(data_array,n_limit,data_count,new_value,current_total) {
	i = (data_count % n_limit);
	
	if (i in data_array) {
		old_value = data_array[i];
		current_total = current_total - 1.0 * old_value + 1.0 * new_value;
		data_array[i] = new_value;
#		print i ":" current_total;
		return current_total;
	}
	else if (i == 0) {  #Edge Case when we are at end of average cycle)
		current_total = current_total + 1.0 * new_value; 
		data_array[i] = new_value;
#		print i ":" current_total;
		return 1.0 * current_total;
	}
	else {
	    current_total = current_total + 1.0 * new_value; 
		data_array[i] = new_value;
#		print i ":" current_total;
		return -1.0 * current_total;
	}
		
}


BEGIN {
		FS=","
		n_moving50  = 0;
		n_moving200 = 0;
		n_data = 0;
		
		delete data_50;
		total_data50 = 0.0
		complete_50 = 0;
		
		delete data_200;
		total_data200 = 0.0
		complete_200 = 0;
		
		prev_moving_diff = 999;  #arbitary number
		
        data_file = "SPY_close_price_5Y.csv"


		print "Data Row ----------------- Golden Cross Event"		
		while (getline < data_file) {
            current_date =$1;
			current_close = strtonum($2); 
			if ($1 ~ /[1234567890]/) {
				n_data++;
				tmp = compute_moving_average(data_50,50,n_data,current_close,total_data50)
			
				if (tmp > 0) { 
					total_data50 = tmp;
					complete_50 = 1;
				}
				else {
					total_data50 = -1.0 * tmp;
					complete_50 = 0;
				}	
#				print n_data "::" total_data50;
				
				tmp200 = compute_moving_average(data_200,200,n_data,current_close,total_data200)
				
#				print "Complete_200 " complete_200
				
				if (tmp200 > 0) { 
					total_data200 = tmp200;
					complete_200 = 1;
				}
				else {
					total_data200 = -1.0 * tmp200;
					complete_200 = 0;
				}	
#				print n_data "* " total_data50 " * " total_data200;
				if (complete_200 > 0)  {
					average_50  = total_data50/50;
					average_200 = total_data200/200;	
					moving_diff = average_50 - average_200; 
					
					if ((moving_diff > 0) && (prev_moving_diff <= 0))
						printf("%d,%10s,%.2f,%.3f,%.3f,%.3f\n",n_data,current_date,current_close,average_50, average_200,moving_diff);
							
					prev_moving_diff = moving_diff;			
				
				}
			}
		}	

	}
	

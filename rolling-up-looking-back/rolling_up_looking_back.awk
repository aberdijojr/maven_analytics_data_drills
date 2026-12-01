#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/rolling-up-looking-back
# d:\tools\bin\gawk -f rolling_up_looking_back.awk coffee_shop_sales.csv
#
# since the data is only for year 2023, so we will skip the year check and focus on the month
# this program uses GAWK True 2D arrays and require GAWK version 4 or higher (best to use version 5)
#
# Answer is 12951
#
#Apr  Lower Manhattan     39159.33         6271
#Apr          Astoria     39477.61         6642
#Apr   Hell's Kitchen     40304.14         7194
#May  Lower Manhattan     51700.07        12541
#May          Astoria     52428.76        12951  <-- answer
#May   Hell's Kitchen     52598.93        12295

BEGIN {
	FS=",";
	months_of_year[1] = "Jan";
	months_of_year[2] = "Feb";
	months_of_year[3] = "Mar";
	months_of_year[4] = "Apr";
	months_of_year[5] = "May";
	months_of_year[6] = "Jun";
      }

$1~/order/ {
		next;
	   }

	{
		n = split($2,arr,"-");
		num_month = arr[2] * 1;
		if (num_month > current_month) current_month = num_month;
		sales[num_month][$3] = sales[num_month][$3]  + $6;

		#print num_month ":" $3 ":" sales[num_month][$3];
	}	

END	{
		for(i=1;i<=current_month;i++) 
			for (j in sales[i]) 
				if (i == 1) {
					printf("%s %16s %12.2f %12.0f\n",months_of_year[i], j, sales[i][j], 0.0); 	
				}
				else {
					diff_last_month = sales[i][j] - sales[i-1][j];
					printf("%s %16s %12.2f %12.0f\n",months_of_year[i], j, sales[i][j], diff_last_month); 			
				}
	}
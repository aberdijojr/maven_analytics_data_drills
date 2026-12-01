#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/estimate-the-estate
# d:\tools\gawk -f estimate_the_estate.awk manhattan_property_sales.csv
# Answer is 19
#


BEGIN {
		FS=",";
		
      }		

$3~/10/ {
			zip_code = $3;
			building_class = $4;
			square_feet = $5;
			sale_price = $6;
			# print zip_code ":" building_class ":" square_feet ":" sale_price;
			
			zip_building_id = zip_code "-" building_class;
			
			if (sale_price > 0) {
				building_count++;
				building_market_value[building_count] = sale_price*1.0;
				building_zip_building_id[building_count] = zip_building_id;
				building_square_feet[building_count] = square_feet; 
				
				zip_building_market_value[zip_building_id] = zip_building_market_value[zip_building_id] + sale_price*1.0;
				zip_building_price_sq_feet[zip_building_id] = zip_building_price_sq_feet[zip_building_id] + (sale_price * 1.0)/(square_feet * 1.0);
				zip_building_count[zip_building_id]++;
			} else {
				building_count++;
				building_market_value[building_count] = -1.0;
				building_zip_building_id[building_count] = zip_building_id;
				building_square_feet[building_count] = square_feet;
			}
				
         }
		 
END {
		for (i in zip_building_price_sq_feet) {
			average_sq_feet_price[i] = zip_building_price_sq_feet[i] / zip_building_count[i];
			print i "," zip_building_price_sq_feet[i] "," zip_building_count[i] ":" average_sq_feet_price[i] ;
		}
		print("\n-------------------------------\n");
		
		for (j=1; j <= building_count; j++) {
			if (building_market_value[j] > 0) {
				printf("%s\t%20.2f\n",j,building_market_value[j]);
			} else {
				m = building_zip_building_id[j];
				building_market_value[j] = average_sq_feet_price[m] *  building_square_feet[j];
				printf("%s\t%20.2f\n",j,building_market_value[j]);
			}
			if (building_market_value[j] > 15000000)  over_15m++;
		}	
		print "\n-------------------------------\n"
		print "There are " over_15m " properties over 15 million";
	}
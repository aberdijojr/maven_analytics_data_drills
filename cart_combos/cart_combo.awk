#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/cart-combos
# d:\tools\gawk.exe -f cart_combo.awk grocery_transactions.csv | d:\tools\sort -n
# answer is 5358
#
#  2706,Bread,Milk
#  2828,Bananas,Eggs
#  2857,Bananas,Tortilla Chips
#  2874,Bananas,Salsa
#  2970,Bananas,Bread
#  4483,Bananas,Milk
#  5358,Salsa,Tortilla Chips

BEGIN {
		FS=",";
		delete transaction_data;
		delete transaction_count;
	}

	{
		# printf("%s,%s\n", $1,$6)

		if ($1 in transaction_data) {
			transaction_data[$1] = (transaction_data[$1] "," $6)
		}
		else {
			transaction_data[$1] = $6;
		}
	}


END	{
		for (i in transaction_data) {
			nn = split(transaction_data[i],unsorted_temp_array,",");
                        n = asort(unsorted_temp_array,temp_array);
			if (n > 1) {
				# print i "--" n "-- " transaction_data[i];
				for (j=1;j<n;j++) {
			    		for (k=j+1;k<=n;k++) {
			    			# print i "," temp_array[j] "," temp_array[k];
						# print temp_array[j] "," temp_array[k];
						product_pair = (temp_array[j] "," temp_array[k]);
						if (product_pair in transaction_count) {
							transaction_count[product_pair] = transaction_count[product_pair] + 1;
						}
						else {
							transaction_count[product_pair] = 1;	
						}

			    		}			
				}		
			}
		}
		for (m in transaction_count) {
			printf("%6d,%s\n",transaction_count[m],m);
		}	
	}
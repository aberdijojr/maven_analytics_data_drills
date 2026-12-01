#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/the-price-is-right
# d:\tools\gawk.exe -f price_is_right.awk transactions.csv
# The datafiles price_history.csv and products.csv should be in same directory as price_is_right.awk
#
# correct answer is 161144
# order_detail_id : pizza id : order date : quantity :::: running total
# 7164:10:2026-02-28:2::::161144    <--- Answer
# 

BEGIN {
        FS=","
		running_total = 0.0;
		
        price_file = "price_history.csv"
		print "Price History";
		
		while (getline < price_file) {
			if ($1 ~ /[1234567890]/) {
                print $1 " " $2 " " $3; 				   
                price_table[$1 " " $2] = $3;
			}	
		}
		print "-------------------------------"
		ntotal = asorti(price_table, sorted);

        current_product_file = "products.csv";
		while (getline < current_product_file) {
			if ($1 ~ /[1234567890]/) {
				current_product_name[$1]  = $2;
				current_product_price[$1] = $3;
			}
		}

	}
	
function lookup_price(id,date) {
	match_found = 0;
	matching_price = "0";
	
	if (id in current_product_price) matching_price = current_product_price[id];
	
	id_query = (id " (.*)");
    for (i=ntotal; i>1; i--) {
        if (match(sorted[i],id_query,arr) >= 1) {
            matching_id = sorted[i];
			if (date >= arr[1]) { 
				matching_price = price_table[sorted[i]]; 
				match_found++; 
                return (matching_price);   
			}	
        }
    }
	return (matching_price);	
}
  

$1 ~ /[1234567890]/ {
						price = lookup_price($4,$3);
						running_total = running_total + price*strtonum($5);
						#print "order_detail_id : pizza id : order date : quantity :::: running total"
						running_total_str = ($1 ":" $4 ":" $3 ":" $5 "::::" running_total);
						#print running_total_str;	

					}
  
	
END {   
		print "order_detail_id : pizza id : order date : quantity :::: running total"
		print running_total_str;
	}

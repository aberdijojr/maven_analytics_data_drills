#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/flatten-the-stack
# d:\tools\gawk -f flatten_the_stack.awk sales_orders.csv 
# answer is 18238.980


BEGIN {
		FS=",";
		delete line_items;
		n_line_item = 0;
		total_online_sales = 0.0
	}

$3~/\[/	{
		record_start = 1;
		order_number = $1;
		order_date = $2;	
		}
		
$1~/\"product_name\"/	{
						n_line_item++
						i = split($0,arr,"\"");
						tmp = arr[i-2];
						line_items["product_name",n_line_item] = tmp;
					}	
					
$0~/\"product_price\"/   {
						i = split($0,arr,": ");
						tmp = arr[i];
						line_items["product_price",n_line_item] = tmp;						
					}

$0~/\"quantity\"/   {
						i = split($0,arr,": ");
						tmp = arr[2];
						line_items["quantity",n_line_item] = tmp;
					}					
								
		
$1~/\]/	{
		record_end = 1;
		order_location = $2;
		}

record_end == 1 {
					record_start = 0;
					record_end = 0;
												
					for (i=1;i<=n_line_item;i++) {
						printf("%s,%s,%s,",order_number,order_date,i);
						printf("%s,", line_items["product_name",i]);
						printf("%s,", line_items["product_price",i]);
						printf("%s,", line_items["quantity",i]);
						printf("%s\n",order_location);
						
						if (order_location == "Online")
							total_online_sales = total_online_sales + 1.0*line_items["product_price",i]*line_items["quantity",i];
						
					}								
					n_line_item = 0;	
				}	
				
END {
		printf("Total Online Sales:   %.2f", total_online_sales);
	}		
#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/full-assembly
# d:\tools\bin\gawk -f full_assembly.awk bike_orders.csv
# Requires version Gawk 4 or higher
#
# Correct Answer is 59642
#
# - Final BOM for All Orders ---------------------
# Chain Pin Link,1085964
# Rear Wheelset,9526
# Chainring Assembly,9526
# Drivetrain Assembly,9526
# Frame Assembly,9526
# Caliper Unit,17809
# Front Wheelset,9526
# Sealed Bearing 608,38104
# M6x30 Hex Bolt,21248
# Fender Kit,7546
# Brake Assembly (Rear),9526
# Brake Assembly (Front),8283
# Front Hub Assembly,9526
# Housing Cable (Brake),17809
# Rim Tape,19052
# Brake Pad (Organic Compound),35618
# Seat Assembly,9526
# M4x15 Hex Bolt,159544
# Kickstand Assembly,5016
# Axle Nut,38104
# Stainless Spoke 2.0mm,419144
# M5x20 Hex Bolt,59642               <---- answer
# Rear Hub Assembly,9526


BEGIN {
		FS=",";
		delete component;
		delete final_bom
		
		bom_file = "bike_bom.csv"
		getline < bom_file  # read header row and discard
		
		while (getline < bom_file) {
			main_part = $1
			sub_part = $2
			sub_quantity = $3									
			component[main_part][sub_part] = sub_quantity							
		}			
		
      }
	  
function add_final_bom(s,c) {
	final_bom[s] = final_bom[s]+c
}	

function process_order(mainp, build_count) {
	if (mainp in component) {
		for (subp in component[mainp]) {
			subp_count = build_count* component[mainp][subp]		
			tmp_c = subp "," subp_count
			#print "+--" tmp_c
			##print "+--" subp "," subp_count*subp_count			
			add_final_bom(subp,subp_count)
			
			mainp2 = subp
			if (mainp2 in component) {
				for (subp2 in component[mainp2]) {
					subp2_count = component[mainp2][subp2]
					tmp_c2 = subp2 "," subp2_count
					#print "+----" tmp_c2
					##print "+----" subp2 "," subp2_count*subp_count
					add_final_bom(subp2,subp2_count*subp_count)
					
					mainp3 = subp2
					if (mainp3 in component)
						for (subp3 in component[mainp3]) {
							subp3_count = component[mainp3][subp3]
							tmp_c3 = subp3 "," subp3_count
							#print "+------" tmp_c3
							##print "+------" subp3 "," subp3_count*subp2_count*subp_count
							add_final_bom(subp3,subp3_count*subp2_count*subp_count)
															
							if (subp3 in component)
								print "****** Abort - Next Level Lookup needed"							
					}		

				}	
			}		
		}
	}	
}



# process the bike orders
FNR==1 {
		#skip the header line
		next
		}
		
	{
		print "Processing Order: " $3
		process_order($3,$4)						
	}
		
END	{

	print "- Final BOM for All Orders ---------------------"
	for (x in final_bom)
		print x "," final_bom[x]
			
	}
			

	
		
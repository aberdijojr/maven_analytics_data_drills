#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/org-chart-overhaul
# Code uses 2D Arrays - Requires Gawk version 4 or higher
# d:\tools\bin\gawk.exe -f org_chart_overhaul.awk OfficeSpace.csv
# 
# Answer is 70
#
#-Name----------------Hierarchy--------------------------------------------------------------------Direct---Total--
#      Bill Lumbergh                                                                                      3    24
#        Bob Slydell  Bill Lumbergh,Bob Slydell                                                           0    0
#         Bob Porter  Bill Lumbergh,Bob Porter                                                            0    0
#   Linda M. Grayson  Bill Lumbergh,Linda M. Grayson                                                      4    21
#       Dom Portwood  Bill Lumbergh,Linda M. Grayson,Dom Portwood                                         3    8
#  Wendy L. Hargrove  Bill Lumbergh,Linda M. Grayson,Wendy L. Hargrove                                    3    3
#      Tom Smykowski  Bill Lumbergh,Linda M. Grayson,Tom Smykowski                                        2    3
#     Nathan R. Ross  Bill Lumbergh,Linda M. Grayson,Nathan R. Ross                                       1    3
#      Peter Gibbons  Bill Lumbergh,Linda M. Grayson,Dom Portwood,Peter Gibbons                           1    1
# Cheryl T. Ackerman  Bill Lumbergh,Linda M. Grayson,Dom Portwood,Peter Gibbons,Cheryl T. Ackerman        0    0
#Samir Nagheenanajar  Bill Lumbergh,Linda M. Grayson,Dom Portwood,Samir Nagheenanajar                     1    1
#     Michael Bolton  Bill Lumbergh,Linda M. Grayson,Dom Portwood,Samir Nagheenanajar,Michael Bolton      0    0
#   Nathan C. Carter  Bill Lumbergh,Linda M. Grayson,Dom Portwood,Nathan C. Carter                        3    3
#      Lydia Bennett  Bill Lumbergh,Linda M. Grayson,Dom Portwood,Nathan C. Carter,Lydia Bennett          0    0
#     Greg S. Torres  Bill Lumbergh,Linda M. Grayson,Dom Portwood,Nathan C. Carter,Greg S. Torres         0    0
#    Alice L. Munroe  Bill Lumbergh,Linda M. Grayson,Dom Portwood,Nathan C. Carter,Alice L. Munroe        0    0
#      Peggy Carlson  Bill Lumbergh,Linda M. Grayson,Wendy L. Hargrove,Peggy Carlson                      0    0
#      Anne Martinez  Bill Lumbergh,Linda M. Grayson,Wendy L. Hargrove,Anne Martinez                      0    0
#     Fred Wilkinson  Bill Lumbergh,Linda M. Grayson,Wendy L. Hargrove,Fred Wilkinson                     0    0
#  Derek P. Phillips  Bill Lumbergh,Linda M. Grayson,Tom Smykowski,Derek P. Phillips                      1    1
#    Sarah J. Greene  Bill Lumbergh,Linda M. Grayson,Tom Smykowski,Derek P. Phillips,Sarah J. Greene      0    0
#   Alan B. Peterson  Bill Lumbergh,Linda M. Grayson,Nathan R. Ross,Alan B. Peterson                      2    2
#   Maria D. Sanchez  Bill Lumbergh,Linda M. Grayson,Nathan R. Ross,Alan B. Peterson,Maria D. Sanchez     0    0
#  Bobbie K. Jenkins  Bill Lumbergh,Linda M. Grayson,Nathan R. Ross,Alan B. Peterson,Bobbie K. Jenkins    0    0
#     Milton Waddams  Bill Lumbergh,Linda M. Grayson,Tom Smykowski,Milton Waddams                         0    0
#------------------------------------
#Sum Total Reports:70


BEGIN {
		FS=",";
		delete people;
		found_names = "";
		sum_total_reports = 0;	
      }

function find_full_hierarchy(name,count,j) {
	for (j=1; j<=count; j++) {
		if (people[j][1] == name) {
			if (found_names == "") {
				if (people[j][2] == "")	found_names = "";
					else found_names = people[j][2];
			}
			else {
				if (!(people[j][2] == "")) {
					found_names =  people[j][2] "," found_names;
				}
				find_full_hierarchy(people[j][2],count);
			}
		}			
	} 		
	return "";
}

function find_total_reports(name,count,j) {
	#print "Checking Total Reports :" name ":" total_reports;
	for (j=1; j<=count; j++) {
		if (people[j][2] == name) {
			total_reports++;
			find_total_reports(people[j][1],line_count);			
		}
	}	
}

function find_direct_reports(name,count,j) {
	for (j=1; j<=count; j++) {
		#print j ":" name ":" people[j][2];
		if (people[j][2] == name) {
			#print "direct " people[j][1];
			found_names = people[j][1] "," found_names;
		}
	}
	return "";
}		

$1~/Name/ {
		next;
	  }	
	  {
		line_count++
	    people[line_count][1] = $1;
		people[line_count][2] = $2;
 	  }

END {		
		printf("-Name---------------");
		printf("-Hierarchy-------------------------------------------------------------------");
		printf("-Direct---Total--\n");
		for(i=1;i<=line_count;i++) {
			found_names = people[i][1];
			find_full_hierarchy(people[i][1], line_count);
			org_hierarchy = found_names;

			found_names = people[i][1];
			find_direct_reports(found_names,line_count)
			direct_reports = split(found_names,arr,",") - 1; #we subtract 1 since found_names is always initialized
			
			if (people[i][1] == org_hierarchy)
				org_hierarchy = " ";
			
			total_reports = 0;
			#print "---------------Start Total Reports:" people[i][1];
			find_total_reports(people[i][1],line_count);
			
			printf("%19s  %-80s    %d    %d\n",people[i][1],org_hierarchy,direct_reports,total_reports);
			sum_total_reports = sum_total_reports + total_reports
		}
		print("------------------------------------");
		print "Sum Total Reports:" sum_total_reports;
							
	}	
	  
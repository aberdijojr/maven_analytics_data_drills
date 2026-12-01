#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/cohort-curve
# d:\tools\bin\gawk.exe -f cohort_curve.awk streaming_subscriptions.csv
# Requires Gawk 4+ for the regex to work properly
# Answer is 30

# ----------------------------------------
# Signup For Target Month 2025-11
#          Total Subscriptions: 1077
#          Total of No Cancellation: 117
#          Max Month of Renewal: 8
# 
# -----------------------------------------------------------
# For Target Month 2025-11 Excluding No Cancellation
# Months Since SignUp --- Raw Count
# -----------------------------------------------------------
#         1                174
#         2                83
#         3                72
#         4                50
#         5                31
#         6                33
#         7                19
#         8                5
# 
# -----------------------------------------------------------
# Generating Cumulative Renewals (Including No Cancellation)
# Cumulative Months Since SignUp -- Raw Count -- Per Cent
#                 1                   584         54.2247
#                 2                   410         38.0687
#                 3                   327         30.3621   <--- answer (rounded down)
#                 4                   255         23.6769
#                 5                   205         19.0344
#                 6                   174         16.156
#                 7                   141         13.0919
#                 8                   122         11.3278

			


function compute_renewal(e_year,e_month,e_day,s_year,s_month,s_day) {
	diff_year  =  e_year - s_year 
	diff_month =  e_month - s_month
	diff_day   =  e_day - s_day
	
	# assume each month has only 30 days
	diff_time = (e_year - s_year)*360 + (e_month - s_month)*30 + e_day - s_day

	# renewals are valid only if renewal date is 1 day after the day of subscription
	# if subscription date is 01-10
	# 1 month renewal - end date must be 02-11
	# 1 month renewal still if end date is 02-10
	# 2 month renewal - end date must be 03-11	
	renewal_months = int(diff_time/30)
	if ((diff_time % 30) == 0)
		renewal_months = renewal_months - 1
	
	return renewal_months
}	


BEGIN	{
			FS=","
			num_no_cancel = 0
			num_signups = 0
			max_renewals = 0
			delete month_since_signup
			date_regex = "^(\[0-9]{4})-(..)-(..)$"
			target_signup_month = "2025-11"
		}
				
$3~target_signup_month	{
			#print $3;
			j = match($3,date_regex,capture);
					
			if (j>0) {
				num_signups = num_signups+1
				s_year = capture[1];
				s_month = capture[2];
				s_day   = capture[3];
				printf("%s,%s,%s --- ",s_year,s_month,s_day)
					
				#print $4
				j = match($4,date_regex,capture);
				if (j>0) {
					e_year = capture[1];
					e_month = capture[2];
					e_day   = capture[3];
					printf("%s,%s,%s   ",e_year,e_month,e_day)
					
					renewals = compute_renewal(e_year,e_month,e_day,s_year,s_month,s_day)
					printf("Renewal: %s \n",renewals)
					max_renewals = (max_renewals > renewals ? max_renewals : renewals)
					if (renewals > 0) 
						month_since_signup[renewals] = month_since_signup[renewals] + 1
				}
				else {
					printf("No Cancellation\n")
					num_no_cancel = num_no_cancel+1
				}
			}	
	}

END {
		print "----------------------------------------"
		print "For Target Month " target_signup_month
		print "\t Total Subscriptions: " num_signups
		print "\t Total of No Cancellation: " num_no_cancel
		print "\t Max Month of Renewal: " max_renewals
		print ""
		print "-----------------------------------------------------------"
		print "For Target Month " target_month " Excluding No Cancellation"
		print "Months Since SignUp --- Raw Count" 
		print "-----------------------------------------------------------"
		for (i=1;i<=max_renewals;i++)
			print "\t" i "\t\t " month_since_signup[i]
		print ""	
		print "-----------------------------------------------------------"
		print "Generating Cumulative Renewals (Including No Cancellation)"
		print "Cumulative Months Since SignUp -- Raw Count -- Per Cent" 
		for (i=1;i<=max_renewals;i++) {
			cumulative = 0
			for (j=i;j<=max_renewals;j++) {
				cumulative = cumulative + month_since_signup[j]
			}
			cumulative = cumulative + num_no_cancel
			print "\t\t" i "\t\t    " cumulative "\t\t" (cumulative)*100.0/num_signups				
		}	
	}	
	
	

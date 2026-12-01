#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/readmission-radar
# d:\tools\gawk -f readmission-radar.awk inpatient_admissions.csv 
# answer is 37.24 --> 37
#
# will use the following functions:
#     Time format to UNIX Epoch : mktime(\"2016 02 26 00 00 00\")  --> 1456416000
#        24 hours is equivalent to 86400 Unix Epoch
#     UNIX EPOCH to Time Format : {print strftime(\"%Y-%M-%d \",1456416000)}

function calculate_unix_time(yyyy_mm_dd_string) {
    gsub(/[-]/," ",yyyy_mm_dd_string);
    time_epoch = mktime(yyyy_mm_dd_string " 00 00 00");
    return time_epoch;
}


BEGIN {
		FS=",";
		delete patient_admission;
		delete patient_discharge;
		admission_count = 0
		thirty_day_readmission_count = 0;

      }

/patient/ {
		next;
	  }

	  {
		admission_count++;
		patient_name = $2;
		if (patient_name in patient_discharge) 
			last_discharge = patient_discharge[patient_name];
		else 
			last_discharge = 0;

		admit_date = calculate_unix_time($3);
		patient_admission[patient_name] = admit_date;
		
		discharge_date = calculate_unix_time($4);
		patient_discharge[patient_name] = discharge_date;

		readmission_interval = admit_date - last_discharge;
		readmission_interval_days = (readmission_interval/86400);
		if (readmission_interval_days <= 30)
			thirty_day_readmission_count++;
		
		print admission_count ":" patient_name ":" admit_date ":" discharge_date ":" (readmission_interval_days);
	  }	

END	{
		printf("30-day Readmission Percentage : %10.2f\n",(thirty_day_readmission_count/admission_count) * 100);
	}

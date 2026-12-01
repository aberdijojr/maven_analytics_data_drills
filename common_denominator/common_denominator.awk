#
# Answer to Maven Analytics Data Drills
# By Ambrosio Berdijo Jr (C) 2026
#
# https://mavenanalytics.io/data-drills/common-denominator
# d:\tools\gawk -f common_denominator.awk campaign_performance.csv
# ANSWER is 1
#
# -Channel -- NumCampaigns ------- Average ctr ----
# Display             9              0.11
# Paid Search        10              4.43   <---- only this row matches the requirement 
# Retargeting        11              1.28
# Video               8              0.34
# Paid Social        12              0.52
#
#
# CAVEAT:  The deta for the impressions field use the numeric format "xxx,xxx,xxx"
#          so we need to use the appostrophe as the delimiter to properly parse the impressions count.
# CAVEAT:  Watch out for the Percentage values when doing the calculations
#          

/\"/	{
			#print $0;
			j = match($0,/\,(.+)\,\"/,arr);
			if (j>0) {
				channel = arr[1];
				printf("%s,",channel);
			}
			
			j = match($0,/\"([0-9\,]+)\"/,arr);
			if (j>0) {
				gsub(/\,/,"",arr[1]);
				impression_count = arr[1]*1.0;
				printf("%d,",impression_count);
			}
			
			j = match($0,/\,([0-9\.]+\%)/,arr);
			if (j>0) {
				ctr = arr[1]*1.0;
				printf("%.2f, ",ctr);
			}

			actual_clicks = impression_count*(ctr/100);    # need to divide by 100 as input data is in percent
			clicks_per_channel[channel] = clicks_per_channel[channel] + actual_clicks;
			campaign_per_channel[channel] = campaign_per_channel[channel] + 1;
			impressions_per_channel[channel] = impressions_per_channel[channel] + impression_count
			printf("%.2f\n",actual_clicks);
		}

END {
		print "-Channel -- NumCampaigns ------- Average ctr ----";
		for (i in campaign_per_channel) {
			average_clicks_per_channel = clicks_per_channel[i]/impressions_per_channel[i];
			printf("%-15s %5d\t\t %6.2f\n",i,campaign_per_channel[i],average_clicks_per_channel*100);
		}	
	}	
//
//  ReportWriter.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "ReportWriter.h"
#import "SelfAdminModel.h"
#import "TrialData.h"

@implementation ReportWriter

+(NSString *) descriptionOfClickCounter: (SAClickCounter)counter {
	switch (counter) {
		case SAClickCounterNone:			return @"none";
		case SAClickCounterCount:			return @"count only";
		case SAClickCounterCountAndTarget:	return @"count and target";
	}
	return @"unknown";
}

+(NSString *) reportForModel: (SelfAdminModel *)model {
	NSMutableString *rpt = [NSMutableString string];
	[rpt appendFormat:@"Data Summary for subject ID %@\n", model.subjectID];

	NSDateFormatter *fmtDT = [[NSDateFormatter alloc] init];
	[fmtDT setDateFormat:@"MM/dd/yyyy hh:mm:ss a"];

	[rpt appendString:@"Session start: "];
	[rpt appendString: [fmtDT stringFromDate: model.sessionStartTime] ?: @""];
	[rpt appendString:@"\nSession end:   "];
	[rpt appendString: [fmtDT stringFromDate: model.sessionEndTime] ?: @""];
	[rpt appendFormat:@"\nClick counter: %@", [self descriptionOfClickCounter:model.clickCounter]];

	[rpt appendString:@"\n\nTrial #   Choice    PR Value   Rate      Latency\n"];
	[rpt appendString:@"-------   ------    --------   ----      -------\n"];

	NSNumberFormatter *fmtRate = [[NSNumberFormatter alloc] init];
	[fmtRate setNumberStyle:NSNumberFormatterDecimalStyle];
	[fmtRate setFormat:@"##0.00"];

	NSInteger nValidTrials = 0;
	NSInteger nTotLatency = 0;
	float nTotRate = 0;
	for (NSUInteger i = 0; i < model.trialList.count; i++) {
		TrialData *td = model.trialList[i];
		if (!td.isCompleted) {
			continue;
		}
		[rpt appendFormat:@"%5lu %7ld %9ld", (unsigned long)(i+1), (long)td.option, (long)td.clickCount];
		[rpt appendFormat:@"        %@", [fmtRate stringFromNumber: td.rateOfResponse]];
		[rpt appendFormat:@" %9ld\n", (long)td.latency];
		nValidTrials++;
		nTotLatency += td.latency;
		nTotRate += [td.rateOfResponse floatValue];
	}
	[rpt appendString:@"\n"];

	if (nValidTrials > 0) {
		[rpt appendFormat:@"Average rate of response: %1.2f\n", nTotRate / nValidTrials];
		[rpt appendFormat:@"Average latency to choose: %ld\n", (long)(nTotLatency / nValidTrials)];
	}
	[rpt appendFormat:@"[1] %@ break point: %ld\n", model.label1,
	 (long)[model breakPointForOption:SAOptionDrug]];
	[rpt appendFormat:@"[2] %@ break point: %ld\n", model.label2,
	 (long)[model breakPointForOption:SAOptionMoney]];

	return rpt;
}

@end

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

+(nullable NSString *) descriptionOfEndReason: (SASessionEndReason)reason {
	switch (reason) {
		case SASessionEndReasonNone:		return nil;
		case SASessionEndReasonCompleted:	return @"all trials completed";
		case SASessionEndReasonTimedOut:	return @"time ran out";
		case SASessionEndReasonStopped:		return @"stopped early (the app was quit)";
	}
	return nil;
}

+(NSArray<TrialData *> *) completedTrialsOfModel: (SelfAdminModel *)model {
	NSMutableArray *trials = [NSMutableArray array];
	for (TrialData *td in model.trialList) {
		if (td.isCompleted) {
			[trials addObject:td];
		}
	}
	return trials;
}

// -- text report

// left-aligned in a column `width` characters wide
+(NSString *) pad: (NSString *)s width: (NSUInteger)width {
	if (s.length >= width) {
		return s;
	}
	return [s stringByPaddingToLength:width withString:@" " startingAtIndex:0];
}

+(NSString *) reportForModel: (SelfAdminModel *)model {
	NSMutableString *rpt = [NSMutableString string];
	[rpt appendFormat:@"Data Summary for subject ID %@\n", model.subjectID];

	NSDateFormatter *fmtDT = [[NSDateFormatter alloc] init];
	[fmtDT setDateFormat:@"MM/dd/yyyy hh:mm:ss a"];

	[rpt appendFormat:@"Session start: %@\n", [fmtDT stringFromDate: model.sessionStartTime] ?: @""];
	[rpt appendFormat:@"Session end:   %@\n", [fmtDT stringFromDate: model.sessionEndTime] ?: @""];
	NSString *ended = [self descriptionOfEndReason:model.endReason];
	if (ended != nil) {
		[rpt appendFormat:@"Ended by:      %@\n", ended];
	}
	[rpt appendFormat:@"Click counter: %@\n", [self descriptionOfClickCounter:model.clickCounter]];

	// The Choice column is as wide as the longest label (at least "Choice").
	NSString *label1 = [model displayLabelForOption:SAOptionDrug];
	NSString *label2 = [model displayLabelForOption:SAOptionMoney];
	NSUInteger choiceWidth = MAX(MAX(label1.length, label2.length), (NSUInteger)6);
	NSString *dashes = [@"" stringByPaddingToLength:choiceWidth withString:@"-" startingAtIndex:0];

	[rpt appendFormat:@"\nTrial #   %@   PR Value      Rate   Latency\n", [self pad:@"Choice" width:choiceWidth]];
	[rpt appendFormat:@"-------   %@   --------   -------   -------\n", dashes];

	NSArray<TrialData *> *trials = [self completedTrialsOfModel:model];
	double totRate = 0;
	NSTimeInterval totLatency = 0;
	for (TrialData *td in trials) {
		NSString *label = (td.option == SAOptionDrug) ? label1 : label2;
		[rpt appendFormat:@"%7ld   %@   %8ld   %7.2f   %7.2f\n",
		 (long)(td.index + 1), [self pad:label width:choiceWidth], (long)td.clickCount,
		 td.rateOfResponse.doubleValue, td.latency];
		totRate += td.rateOfResponse.doubleValue;
		totLatency += td.latency;
	}
	[rpt appendString:@"\n"];

	if (trials.count > 0) {
		[rpt appendFormat:@"Average rate of response: %.2f\n", totRate / trials.count];
		[rpt appendFormat:@"Average latency to choose: %.2f\n", totLatency / trials.count];
	}
	[rpt appendFormat:@"[1] %@ break point: %ld\n", model.label1,
	 (long)[model breakPointForOption:SAOptionDrug]];
	[rpt appendFormat:@"[2] %@ break point: %ld\n", model.label2,
	 (long)[model breakPointForOption:SAOptionMoney]];

	return rpt;
}

// -- CSV

// A CSV field, quoted when it holds a comma, quote or line break (RFC 4180).
+(NSString *) csvField: (NSString *)s {
	NSCharacterSet *special = [NSCharacterSet characterSetWithCharactersInString:@",\"\r\n"];
	if ([s rangeOfCharacterFromSet:special].location == NSNotFound) {
		return s;
	}
	return [NSString stringWithFormat:@"\"%@\"", [s stringByReplacingOccurrencesOfString:@"\"" withString:@"\"\""]];
}

+(NSString *) csvForModel: (SelfAdminModel *)model {
	NSMutableString *csv = [NSMutableString stringWithString:
		@"subject_id,session_start,trial,option,label,pr_value,rate,latency_s,click_counter\n"];

	NSISO8601DateFormatter *iso = [[NSISO8601DateFormatter alloc] init];
	iso.timeZone = [NSTimeZone localTimeZone];
	NSString *start = model.sessionStartTime ? [iso stringFromDate:model.sessionStartTime] : @"";
	NSString *subject = [self csvField:model.subjectID ?: @""];
	NSString *counter = [self csvField:[self descriptionOfClickCounter:model.clickCounter]];

	for (TrialData *td in [self completedTrialsOfModel:model]) {
		[csv appendFormat:@"%@,%@,%ld,%ld,%@,%ld,%.2f,%.2f,%@\n",
		 subject, start, (long)(td.index + 1), (long)td.option,
		 [self csvField:[model displayLabelForOption:td.option]],
		 (long)td.clickCount, td.rateOfResponse.doubleValue, td.latency, counter];
	}
	return csv;
}

@end

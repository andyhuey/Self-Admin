//
//  PRSchedule.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "PRSchedule.h"
#import "Constants.h"

static NSString * const LastPrValuesKey = @"LastPrValues";

@implementation PRSchedule

+(NSArray<NSNumber *> *) defaultValuesForCount: (NSInteger)count {
	NSMutableArray<NSNumber *> *values = [NSMutableArray arrayWithCapacity:MAX(count, 0)];
	NSInteger prev = 0;
	NSInteger n = 1;
	for (; n <= count; n++) {
		NSInteger v = PRScheduleScale * (lround(5.0 * exp(0.2 * n)) - 5);
		if (v > MaxPrValue || v <= prev) {
			break;
		}
		[values addObject:@(v)];
		prev = v;
	}
	// Past the limit: equal steps up to MaxPrValue for the rows left.
	NSInteger remaining = count - (n - 1);
	if (remaining > 0) {
		NSInteger step = MAX(1, (MaxPrValue - prev) / remaining);
		for (NSInteger i = 1; i <= remaining; i++) {
			[values addObject:@(prev + step * i)];
		}
	}
	return values;
}

+(NSArray<NSNumber *> *) initialValuesForCount: (NSInteger)count {
	return [self initialValuesForCount:count defaults:[NSUserDefaults standardUserDefaults]];
}

+(NSArray<NSNumber *> *) lastUsedValues {
	return [self lastUsedValuesInDefaults:[NSUserDefaults standardUserDefaults]];
}

+(void) saveLastUsedValues: (NSArray<NSNumber *> *)values {
	[self saveLastUsedValues:values toDefaults:[NSUserDefaults standardUserDefaults]];
}

+(NSArray<NSNumber *> *) initialValuesForCount: (NSInteger)count defaults: (NSUserDefaults *)defaults {
	NSArray<NSNumber *> *last = [self lastUsedValuesInDefaults:defaults];
	if (last.count == (NSUInteger)count) {
		return last;
	}
	return [self defaultValuesForCount:count];
}

+(NSArray<NSNumber *> *) lastUsedValuesInDefaults: (NSUserDefaults *)defaults {
	id saved = [defaults objectForKey:LastPrValuesKey];
	if (![saved isKindOfClass:[NSArray class]]) {
		return nil;
	}
	for (id v in saved) {
		if (![v isKindOfClass:[NSNumber class]]
			|| [v integerValue] < 1 || [v integerValue] > MaxPrValue) {
			return nil;
		}
	}
	return saved;
}

+(void) saveLastUsedValues: (NSArray<NSNumber *> *)values toDefaults: (NSUserDefaults *)defaults {
	[defaults setObject:values forKey:LastPrValuesKey];
}

@end

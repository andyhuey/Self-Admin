//
//  PRSchedule.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//
//  Progressive-ratio values for the setup screen: the default schedule and
//  the most recently used list.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface PRSchedule : NSObject

// The default schedule: the Richardson & Roberts (1996) exponential series,
// round(5 * e^(0.2 n)) - 5 for n = 1, 2, ..., times PRScheduleScale (10):
// 10, 20, 40, 60, 90, 120, 150, 200, 250, 320, ...
// Once the series would pass MaxPrValue (after row 38), the remaining rows
// rise in equal steps up to MaxPrValue, so every value stays valid and
// increasing.
+(NSArray<NSNumber *> *) defaultValuesForCount: (NSInteger)count;

// What the setup screen starts with: the list from the last session that
// was started, if it has exactly `count` valid values; otherwise the default.
+(NSArray<NSNumber *> *) initialValuesForCount: (NSInteger)count;

// The list from the last session that was started, or nil.
+(nullable NSArray<NSNumber *> *) lastUsedValues;
+(void) saveLastUsedValues: (NSArray<NSNumber *> *)values;

// The same, with the user defaults to use (the methods above use the
// standard user defaults; tests pass their own).
+(NSArray<NSNumber *> *) initialValuesForCount: (NSInteger)count defaults: (NSUserDefaults *)defaults;
+(nullable NSArray<NSNumber *> *) lastUsedValuesInDefaults: (NSUserDefaults *)defaults;
+(void) saveLastUsedValues: (NSArray<NSNumber *> *)values toDefaults: (NSUserDefaults *)defaults;

@end

NS_ASSUME_NONNULL_END

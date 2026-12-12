//
//  ReportWriter.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//
//  Builds the results from a finished session: the text report people read,
//  and a CSV of the completed trials for analysis. No file I/O; see
//  ResultsStore.
//

#import <Foundation/Foundation.h>
@class SelfAdminModel;

NS_ASSUME_NONNULL_BEGIN

@interface ReportWriter : NSObject

+(NSString *) reportForModel: (SelfAdminModel *)model;

// One header row, then one row per completed trial:
// subject_id,session_start,trial,option,label,pr_value,rate,latency_s,click_counter
+(NSString *) csvForModel: (SelfAdminModel *)model;

@end

NS_ASSUME_NONNULL_END

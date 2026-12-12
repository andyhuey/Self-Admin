//
//  ReportWriter.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//
//  Builds the text of the results report from a finished session.
//  No file I/O; see ResultsStore.
//

#import <Foundation/Foundation.h>
@class SelfAdminModel;

NS_ASSUME_NONNULL_BEGIN

@interface ReportWriter : NSObject

+(NSString *) reportForModel: (SelfAdminModel *)model;

@end

NS_ASSUME_NONNULL_END

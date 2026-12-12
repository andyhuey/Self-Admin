//
//  SelfAdminModel.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "Constants.h"
@class TrialData;

@interface SelfAdminModel : NSObject

// setup variables
@property (nonatomic, copy) NSString *label1;	// drug
@property (nonatomic, copy) NSString *label2;	// money
@property (nonatomic, copy) NSString *subjectID;
@property (nonatomic) NSInteger sessionLength;	// minutes
@property (nonatomic) NSInteger numberOfTrials;
@property (nonatomic, readonly) NSMutableArray<TrialData *> *trialList;

// trial results
@property (nonatomic, copy) NSDate *sessionStartTime;
@property (nonatomic, copy) NSDate *sessionEndTime;
@property (nonatomic) NSInteger breakPt1;
@property (nonatomic) NSInteger breakPt2;
@property (nonatomic) NSInteger choiceCount1;	// completed trials per option
@property (nonatomic) NSInteger choiceCount2;
@property (nonatomic, readonly) NSMutableString *rptData;

-(void) initTrialList;
-(BOOL) isPrArrayValid;
-(BOOL) isPrArrayProgressive;
-(NSString *) imagePathForOption: (SAOption)option index: (NSInteger)index;
// Builds the report and writes it to ~/Documents/SelfAdmin Results/,
// never overwriting an existing file (adds .1, .2, ... instead).
// Returns the path written, or nil (with *error set) if the write failed.
-(NSString *) writeResultsToFile: (NSError **)error;
// The results file's name without any .1/.2 suffix (no folder),
// e.g. "XXX.12122026.1430.TXT".
-(NSString *) resultsFileName;
// The subject ID with characters macOS can't have in a file name replaced
// by "_", leading dots and outer spaces removed, and cut to a safe length.
+(NSString *) fileNameSafeSubjectID: (NSString *)subjectID;
// Writes the already-built report to the given path.
-(BOOL) writeReportToPath: (NSString *)path error: (NSError **)error;

@end

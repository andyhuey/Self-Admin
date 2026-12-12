//
//  ResultsStore.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//
//  Where results files go and what they're called, and writing them.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ResultsStore : NSObject

// ~/Documents/SelfAdmin Results/, created if needed.
+(nullable NSURL *) defaultFolderURL: (NSError **)error;

// The subject ID with characters macOS can't have in a file name replaced
// by "_", leading dots and outer spaces removed, and cut to a safe length.
+(NSString *) fileNameSafeSubjectID: (nullable NSString *)subjectID;

// "ID.MMddyyyy.HHmm" (24-hour time), from the cleaned-up subject ID.
+(NSString *) baseNameForSubjectID: (nullable NSString *)subjectID startTime: (NSDate *)startTime;

// "ID.MMddyyyy.HHmm.TXT": the name a file gets when it's the first one.
+(NSString *) fileNameForSubjectID: (nullable NSString *)subjectID startTime: (NSDate *)startTime;

// Writes the report into the folder as baseName.TXT, or baseName.1.TXT,
// .2, ... if that's taken; never overwrites. Returns the path written, or
// nil with *error set.
+(nullable NSString *) writeReport: (NSString *)report
						  toFolder: (NSURL *)folder
						  baseName: (NSString *)baseName
							 error: (NSError **)error;

// Writes the report to exactly this path (replacing any file there).
+(BOOL) writeReport: (NSString *)report toPath: (NSString *)path error: (NSError **)error;

@end

NS_ASSUME_NONNULL_END

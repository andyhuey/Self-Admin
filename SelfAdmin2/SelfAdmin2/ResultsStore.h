//
//  ResultsStore.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//
//  Where results files go and what they're called, and writing them.
//  Each session writes two UTF-8 files with the same name: the report
//  (.TXT) and the per-trial CSV (.csv).
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface ResultsStore : NSObject

// -- the results folder

// ~/Documents/SelfAdmin Results/ (not created by this call).
+(NSURL *) defaultFolderURL;

// The folder chosen on the setup screen, or the default if none was chosen.
+(NSURL *) folderURLInDefaults: (NSUserDefaults *)defaults;
// Remembers the chosen folder; nil forgets it (back to the default).
+(void) saveFolderURL: (nullable NSURL *)folder toDefaults: (NSUserDefaults *)defaults;

// Makes sure the folder can be written to before a session starts: the
// default folder is created if needed; a chosen folder must already exist
// (it may be on a drive that isn't connected). NO with *error set if not.
+(BOOL) prepareFolder: (NSURL *)folder error: (NSError **)error;

// -- names

// The subject ID with characters macOS can't have in a file name replaced
// by "_", leading dots and outer spaces removed, and cut to a safe length.
+(NSString *) fileNameSafeSubjectID: (nullable NSString *)subjectID;

// "ID.MMddyyyy.HHmm" (24-hour time), from the cleaned-up subject ID.
+(NSString *) baseNameForSubjectID: (nullable NSString *)subjectID startTime: (NSDate *)startTime;

// "ID.MMddyyyy.HHmm.TXT": the report's name when it's the first one.
+(NSString *) fileNameForSubjectID: (nullable NSString *)subjectID startTime: (NSDate *)startTime;

// -- writing

// Writes baseName.TXT and baseName.csv into the folder, or baseName.1.TXT
// and baseName.1.csv, .2, ... if either name is taken; never overwrites.
// Returns the report's path, or nil with *error set.
+(nullable NSString *) writeReport: (NSString *)report
							   csv: (NSString *)csv
						  toFolder: (NSURL *)folder
						  baseName: (NSString *)baseName
							 error: (NSError **)error;

// Writes the report to exactly this path, and the CSV next to it with the
// extension changed to .csv (replacing any files there).
+(BOOL) writeReport: (NSString *)report csv: (NSString *)csv toPath: (NSString *)path error: (NSError **)error;

@end

NS_ASSUME_NONNULL_END

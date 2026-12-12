//
//  ResultsStore.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "ResultsStore.h"
#import "Constants.h"

@implementation ResultsStore

static NSString * const ResultsFolderKey = @"ResultsFolder";

// -- the results folder

+(NSURL *) defaultFolderURL {
	NSURL *docs = [[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory
														inDomains:NSUserDomainMask].firstObject;
	return [docs URLByAppendingPathComponent:ResultsFolderName isDirectory:YES];
}

+(NSURL *) folderURLInDefaults: (NSUserDefaults *)defaults {
	NSString *path = [defaults stringForKey:ResultsFolderKey];
	if (path.length > 0) {
		return [NSURL fileURLWithPath:path isDirectory:YES];
	}
	return [self defaultFolderURL];
}

+(void) saveFolderURL: (NSURL *)folder toDefaults: (NSUserDefaults *)defaults {
	if (folder == nil || [folder.path isEqualToString:[self defaultFolderURL].path]) {
		[defaults removeObjectForKey:ResultsFolderKey];
	} else {
		[defaults setObject:folder.path forKey:ResultsFolderKey];
	}
}

+(BOOL) prepareFolder: (NSURL *)folder error: (NSError **)error {
	NSFileManager *fm = [NSFileManager defaultManager];
	if ([folder.path isEqualToString:[self defaultFolderURL].path]) {
		return [fm createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:nil error:error];
	}
	BOOL isDir = NO;
	if ([fm fileExistsAtPath:folder.path isDirectory:&isDir] && isDir) {
		return YES;
	}
	if (error) {
		*error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileNoSuchFileError
								 userInfo:@{ NSLocalizedDescriptionKey:
			[NSString stringWithFormat:@"The results folder “%@” can't be found. "
			 "If it's on a drive that isn't connected, connect it, or choose another folder.",
			 folder.path] }];
	}
	return NO;
}

// -- names

+(NSString *) fileNameSafeSubjectID: (NSString *)subjectID {
	// "/" and ":" are the separators macOS forbids in names; control
	// characters (tabs, newlines, ...) are replaced too.
	NSMutableCharacterSet *bad = [NSMutableCharacterSet controlCharacterSet];
	[bad formUnionWithCharacterSet:[NSCharacterSet newlineCharacterSet]];
	[bad addCharactersInString:@"/:"];
	NSArray *parts = [(subjectID ?: @"") componentsSeparatedByCharactersInSet:bad];
	NSString *safe = [parts componentsJoinedByString:@"_"];

	// No leading/trailing spaces, and no leading dots (they hide the file).
	safe = [safe stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
	while ([safe hasPrefix:@"."]) {
		safe = [safe substringFromIndex:1];
	}

	// Keep the whole name well under the 255-byte limit.
	if (safe.length > MaxSubjectIDFileNameLength) {
		// cut at a character boundary (don't split an emoji or accent)
		NSRange r = [safe rangeOfComposedCharacterSequenceAtIndex:MaxSubjectIDFileNameLength];
		safe = [safe substringToIndex:r.location];
	}

	return (safe.length > 0) ? safe : DefaultSubjectID;
}

+(NSString *) baseNameForSubjectID: (NSString *)subjectID startTime: (NSDate *)startTime {
	NSDateFormatter *fmtFN = [[NSDateFormatter alloc] init];
	fmtFN.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
	[fmtFN setDateFormat:@"MMddyyyy.HHmm"];
	return [NSString stringWithFormat:@"%@.%@",
			[self fileNameSafeSubjectID:subjectID], [fmtFN stringFromDate:startTime]];
}

+(NSString *) fileNameForSubjectID: (NSString *)subjectID startTime: (NSDate *)startTime {
	return [[self baseNameForSubjectID:subjectID startTime:startTime] stringByAppendingString:@".TXT"];
}

// -- writing

+(NSString *) writeReport: (NSString *)report
					  csv: (NSString *)csv
				 toFolder: (NSURL *)folder
				 baseName: (NSString *)baseName
					error: (NSError **)error {
	// Never overwrite: if either name is taken, try baseName.1, .2, ...
	// Writing "without overwriting" makes the existence check and the write
	// one step, so two sessions can't claim the same name.
	NSData *reportData = [report dataUsingEncoding:NSUTF8StringEncoding];
	NSData *csvData = [csv dataUsingEncoding:NSUTF8StringEncoding];
	NSFileManager *fm = [NSFileManager defaultManager];

	for (NSInteger n = 0; n <= MaxResultsFileSuffix; n++) {
		NSString *stem = (n == 0) ? baseName : [NSString stringWithFormat:@"%@.%ld", baseName, (long)n];
		NSString *reportPath = [folder.path stringByAppendingPathComponent:[stem stringByAppendingString:@".TXT"]];
		NSString *csvPath = [folder.path stringByAppendingPathComponent:[stem stringByAppendingString:@".csv"]];

		NSError *writeError = nil;
		if (![reportData writeToFile:reportPath options:NSDataWritingWithoutOverwriting error:&writeError]) {
			if ([self isFileExistsError:writeError]) {
				continue;
			}
			if (error) *error = writeError;
			return nil;
		}
		if (![csvData writeToFile:csvPath options:NSDataWritingWithoutOverwriting error:&writeError]) {
			// keep the pair together: give the report's name back and move on
			[fm removeItemAtPath:reportPath error:nil];
			if ([self isFileExistsError:writeError]) {
				continue;
			}
			if (error) *error = writeError;
			return nil;
		}
		return reportPath;
	}
	if (error) {
		*error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileWriteFileExistsError
								 userInfo:@{ NSLocalizedDescriptionKey:
		  [NSString stringWithFormat:@"Too many results files named %@.", baseName] }];
	}
	return nil;
}

+(BOOL) isFileExistsError: (NSError *)error {
	return [error.domain isEqualToString:NSCocoaErrorDomain] && error.code == NSFileWriteFileExistsError;
}

+(BOOL) writeReport: (NSString *)report csv: (NSString *)csv toPath: (NSString *)path error: (NSError **)error {
	NSString *csvPath = [[path stringByDeletingPathExtension] stringByAppendingPathExtension:@"csv"];
	return [report writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:error]
		&& [csv writeToFile:csvPath atomically:YES encoding:NSUTF8StringEncoding error:error];
}

@end

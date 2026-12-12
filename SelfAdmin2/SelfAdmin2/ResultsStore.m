//
//  ResultsStore.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "ResultsStore.h"
#import "Constants.h"

@implementation ResultsStore

+(NSURL *) defaultFolderURL: (NSError **)error {
	NSFileManager *fm = [NSFileManager defaultManager];
	NSURL *docs = [fm URLForDirectory:NSDocumentDirectory inDomain:NSUserDomainMask
					appropriateForURL:nil create:YES error:error];
	if (docs == nil) {
		return nil;
	}
	NSURL *folder = [docs URLByAppendingPathComponent:ResultsFolderName isDirectory:YES];
	if (![fm createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:nil error:error]) {
		return nil;
	}
	return folder;
}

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

+(NSString *) writeReport: (NSString *)report
				 toFolder: (NSURL *)folder
				 baseName: (NSString *)baseName
					error: (NSError **)error {
	// Never overwrite: if the name is taken, try baseName.1.TXT, .2, ...
	// Writing "without overwriting" makes the existence check and the write
	// one step, so two sessions can't claim the same name.
	NSData *data = [report dataUsingEncoding:NSUnicodeStringEncoding];	// UTF-16 with BOM
	for (NSInteger n = 0; n <= MaxResultsFileSuffix; n++) {
		NSString *name = (n == 0)
			? [baseName stringByAppendingString:@".TXT"]
			: [NSString stringWithFormat:@"%@.%ld.TXT", baseName, (long)n];
		NSString *path = [folder.path stringByAppendingPathComponent:name];
		NSError *writeError = nil;
		if ([data writeToFile:path options:NSDataWritingWithoutOverwriting error:&writeError]) {
			return path;
		}
		if (!([writeError.domain isEqualToString:NSCocoaErrorDomain]
			  && writeError.code == NSFileWriteFileExistsError)) {
			if (error) *error = writeError;
			return nil;
		}
	}
	if (error) {
		*error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFileWriteFileExistsError
								 userInfo:@{ NSLocalizedDescriptionKey:
		  [NSString stringWithFormat:@"Too many results files named %@.", baseName] }];
	}
	return nil;
}

+(BOOL) writeReport: (NSString *)report toPath: (NSString *)path error: (NSError **)error {
	return [report writeToFile:path atomically:YES encoding:NSUnicodeStringEncoding error:error];
}

@end

//
//  SelfAdminModel.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "SelfAdminModel.h"
#import "TrialData.h"

@implementation SelfAdminModel

-(instancetype) init {
	if (self = [super init]) {
		_trialList = [[NSMutableArray alloc] initWithCapacity: MaxNumOfTrials];
		_rptData = [[NSMutableString alloc] init];
	}
	return self;
}

-(void) initTrialList {
	// assume we already have # of trials set.
	for (NSInteger i = 0; i < self.numberOfTrials; i++) {
		[self.trialList addObject:[[TrialData alloc] initWithIndex: i]];
	}
}

-(BOOL) isPrArrayValid {
	// returns true if array contains valid values
	for (TrialData *td in self.trialList) {
		NSInteger iCurrVal = td.prValue;
		if (iCurrVal <= 0 || iCurrVal >= 99999) {
			return NO;
		}
	}
	return YES;
}

-(BOOL) isPrArrayProgressive {
	// returns true if array is progressive
	NSInteger iPrevVal = 0;
	for (TrialData *td in self.trialList) {
		NSInteger iCurrVal = td.prValue;
		if (iCurrVal <= iPrevVal) {
			return NO;
		}
		iPrevVal = iCurrVal;
	}
	return YES;
}

-(NSString *) imagePathForOption: (SAOption)option index: (NSInteger)index {
	if (index >= NumberOfImages)
		index = NumberOfImages - 1;

	NSString *name;
	if (option == SAOptionDrug) {
		name = [NSString stringWithFormat:@"drug%ld.png", (long)index];
	} else if (option == SAOptionMoney) {
		name = [NSString stringWithFormat:@"money%ld.png", (long)index];
	} else {
		return nil;
	}

	// An "images" folder next to the app (where the 2011 version looked) wins,
	// so lab-specific images can be swapped in; otherwise use the bundled ones.
	NSString *appFolder = [[[NSBundle mainBundle] bundlePath] stringByDeletingLastPathComponent];
	NSString *overridePath = [[appFolder stringByAppendingPathComponent:@"images"]
							  stringByAppendingPathComponent:name];
	if ([[NSFileManager defaultManager] fileExistsAtPath:overridePath]) {
		return overridePath;
	}
	return [[NSBundle mainBundle] pathForResource:name ofType:nil inDirectory:@"images"];
}

-(NSString *) writeResultsToFile: (NSError **)error {
	NSMutableString *rpt = self.rptData;
	[rpt appendFormat:@"Data Summary for subject ID %@\n", self.subjectID];

	NSDateFormatter *fmtDT = [[NSDateFormatter alloc] init];
	[fmtDT setDateFormat:@"MM/dd/yyyy hh:mm:ss a"];

	[rpt appendString:@"Session start: "];
	[rpt appendString: [fmtDT stringFromDate: self.sessionStartTime]];
	[rpt appendString:@"\nSession end:   "];
	[rpt appendString: [fmtDT stringFromDate: self.sessionEndTime]];

	[rpt appendString:@"\n\nTrial #   Choice    PR Value   Rate      Latency\n"];
	[rpt appendString:@"-------   ------    --------   ----      -------\n"];

	NSNumberFormatter *fmtRate = [[NSNumberFormatter alloc] init];
	[fmtRate setNumberStyle:NSNumberFormatterDecimalStyle];
	[fmtRate setFormat:@"##0.00"];

	self.breakPt1 = 0;
	self.breakPt2 = 0;
	self.choiceCount1 = 0;
	self.choiceCount2 = 0;
	NSInteger nValidTrials = 0;
	NSInteger nTotLatency = 0;
	float nTotRate = 0;
	for (NSUInteger i = 0; i < self.trialList.count; i++) {
		TrialData *td = self.trialList[i];
		if (td.clickCount <= 0) {
			continue;
		}
		[rpt appendFormat:@"%5lu %7ld %9ld", (unsigned long)(i+1), (long)td.option, (long)td.clickCount];
		[rpt appendFormat:@"        %@", [fmtRate stringFromNumber: td.rateOfResponse]];
		[rpt appendFormat:@" %9ld\n", (long)td.latency];
		if (td.option == SAOptionDrug) {
			self.breakPt1 = MAX(self.breakPt1, td.clickCount);
			self.choiceCount1++;
		} else {
			self.breakPt2 = MAX(self.breakPt2, td.clickCount);
			self.choiceCount2++;
		}
		nValidTrials++;
		nTotLatency += td.latency;
		nTotRate += [td.rateOfResponse floatValue];
	}
	[rpt appendString:@"\n"];

	if (nValidTrials > 0) {
		[rpt appendFormat:@"Average rate of response: %1.2f\n", nTotRate / nValidTrials];
		[rpt appendFormat:@"Average latency to choose: %ld\n", (long)(nTotLatency / nValidTrials)];
	}
	[rpt appendFormat:@"[1] %@ break point: %ld\n", self.label1, (long)self.breakPt1];
	[rpt appendFormat:@"[2] %@ break point: %ld\n", self.label2, (long)self.breakPt2];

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

	// Never overwrite: if the name is taken, try ID.date.time.1.TXT, .2, ...
	// Writing "without overwriting" makes the existence check and the write
	// one step, so two sessions can't claim the same name.
	NSData *data = [self.rptData dataUsingEncoding:NSUnicodeStringEncoding];
	NSString *baseName = [self resultsBaseName];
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

// "ID.MMddyyyy.HHmm" from the cleaned-up subject ID and the session start
// (24-hour time).
-(NSString *) resultsBaseName {
	NSDateFormatter *fmtFN = [[NSDateFormatter alloc] init];
	fmtFN.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
	[fmtFN setDateFormat:@"MMddyyyy.HHmm"];
	return [NSString stringWithFormat:@"%@.%@",
			[SelfAdminModel fileNameSafeSubjectID:self.subjectID],
			[fmtFN stringFromDate: self.sessionStartTime]];
}

-(NSString *) resultsFileName {
	return [[self resultsBaseName] stringByAppendingString:@".TXT"];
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

-(BOOL) writeReportToPath: (NSString *)path error: (NSError **)error {
	return [self.rptData writeToFile: path
						  atomically:YES
							encoding:NSUnicodeStringEncoding
							   error:error];
}

@end

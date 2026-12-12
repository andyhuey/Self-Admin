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
		_clickCounter = DefaultClickCounter;
	}
	return self;
}

-(void) initTrialList {
	// assume we already have # of trials set.
	for (NSInteger i = 0; i < self.numberOfTrials; i++) {
		[self.trialList addObject:[[TrialData alloc] initWithIndex: i]];
	}
}

-(NSArray<NSNumber *> *) prValues {
	NSMutableArray *values = [NSMutableArray arrayWithCapacity:self.trialList.count];
	for (TrialData *td in self.trialList) {
		[values addObject:@(td.prValue)];
	}
	return values;
}

-(void) setPrValues: (NSArray<NSNumber *> *)values {
	for (NSUInteger i = 0; i < self.trialList.count && i < values.count; i++) {
		self.trialList[i].prValue = values[i].integerValue;
	}
}

-(BOOL) isPrArrayValid {
	// returns true if array contains valid values
	for (TrialData *td in self.trialList) {
		NSInteger iCurrVal = td.prValue;
		if (iCurrVal <= 0 || iCurrVal > MaxPrValue) {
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

-(NSString *) displayLabelForOption: (SAOption)option {
	NSString *label = (option == SAOptionDrug) ? self.label1 : self.label2;
	if (label.length > 0) {
		return label;
	}
	return [NSString stringWithFormat:@"%ld", (long)option];
}

// -- results

-(NSInteger) breakPointForOption: (SAOption)option {
	NSInteger bp = 0;
	for (TrialData *td in self.trialList) {
		if (td.isCompleted && td.option == option) {
			bp = MAX(bp, td.clickCount);
		}
	}
	return bp;
}

-(NSInteger) choicesEarnedForOption: (SAOption)option {
	NSInteger n = 0;
	for (TrialData *td in self.trialList) {
		if (td.isCompleted && td.option == option) {
			n++;
		}
	}
	return n;
}

@end

//
//  SessionEngine.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "SessionEngine.h"
#import "SelfAdminModel.h"
#import "TrialData.h"

@implementation SessionEngine {
	SAClock clock;
	NSDate *deadline;
	NSDate *choiceStartTime;	// for latency
	NSDate *trialStartTime;		// for rate of response
	NSInteger drugIndex;		// choices made per option = position in the PR list
	NSInteger moneyIndex;
}

-(instancetype) initWithModel: (SelfAdminModel *)model clock: (SAClock)aClock {
	if (self = [super init]) {
		_model = model;
		clock = aClock ?: ^NSDate *{ return [NSDate date]; };
		_state = SASessionStateNotStarted;
		_currentOption = SAOptionNone;
	}
	return self;
}

-(instancetype) initWithModel: (SelfAdminModel *)model {
	return [self initWithModel:model clock:nil];
}

-(BOOL) isRunning {
	return self.state == SASessionStateChoosing || self.state == SASessionStateResponding;
}

-(NSTimeInterval) timeRemaining {
	if (deadline == nil) {
		return self.model.sessionLength * 60;
	}
	return MAX(0, [deadline timeIntervalSinceDate:clock()]);
}

-(NSInteger) choicesMadeForOption: (SAOption)option {
	if (option == SAOptionDrug) return drugIndex;
	if (option == SAOptionMoney) return moneyIndex;
	return 0;
}

-(void) setState: (SASessionState)state {
	_state = state;
	[self.delegate sessionEngineDidChangeState:self];
}

// -- inputs

-(void) start {
	if (self.state != SASessionStateNotStarted) {
		return;
	}
	NSDate *now = clock();
	self.model.sessionStartTime = now;
	deadline = [now dateByAddingTimeInterval: self.model.sessionLength * 60];
	_currentTrialIndex = 0;
	drugIndex = 0;
	moneyIndex = 0;
	if (self.model.numberOfTrials < 1) {
		[self finishWithReason:SASessionEndReasonCompleted];
		return;
	}
	[self beginChoice];
}

-(void) choose: (SAOption)option {
	if (self.state != SASessionStateChoosing
		|| (option != SAOptionDrug && option != SAOptionMoney)) {
		return;
	}
	NSDate *now = clock();

	// latency: seconds from the choice screen to the choice
	TrialData *td = self.model.trialList[self.currentTrialIndex];
	td.latency = [now timeIntervalSinceDate:choiceStartTime];
	td.option = option;
	choiceStartTime = nil;

	// Each option climbs the shared PR list on its own.
	NSInteger prIndex;
	if (option == SAOptionDrug) {
		prIndex = drugIndex++;
	} else {
		prIndex = moneyIndex++;
	}
	_targetClicks = self.model.trialList[prIndex].prValue;
	_currentOption = option;
	_clickCount = 0;
	trialStartTime = now;
	self.state = SASessionStateResponding;
}

-(void) click {
	if (self.state != SASessionStateResponding) {
		return;
	}
	_clickCount++;
	if ([self.delegate respondsToSelector:@selector(sessionEngineDidCountClick:)]) {
		[self.delegate sessionEngineDidCountClick:self];
	}
	if (self.clickCount < self.targetClicks) {
		return;
	}

	// target reached: record the trial
	NSTimeInterval elapsed = [clock() timeIntervalSinceDate:trialStartTime];
	trialStartTime = nil;
	TrialData *td = self.model.trialList[self.currentTrialIndex];
	td.rateOfResponse = @((float)(self.clickCount / elapsed));
	td.clickCount = self.clickCount;

	_currentTrialIndex++;
	if (self.currentTrialIndex >= self.model.numberOfTrials) {
		[self finishWithReason:SASessionEndReasonCompleted];
	} else {
		[self beginChoice];
	}
}

-(void) tick {
	if (!self.isRunning) {
		return;
	}
	if ([deadline timeIntervalSinceDate:clock()] <= 0) {
		[self finishWithReason:SASessionEndReasonTimedOut];
	}
}

-(void) stop {
	if (!self.isRunning) {
		return;
	}
	[self finishWithReason:SASessionEndReasonStopped];
}

// -- transitions

-(void) beginChoice {
	_currentOption = SAOptionNone;
	_targetClicks = 0;
	_clickCount = 0;
	choiceStartTime = clock();
	self.state = SASessionStateChoosing;
}

-(BOOL) didTimeOut {
	return self.endReason == SASessionEndReasonTimedOut;
}

-(void) finishWithReason: (SASessionEndReason)reason {
	_endReason = reason;
	self.model.endReason = reason;
	self.model.sessionEndTime = clock();
	choiceStartTime = nil;
	trialStartTime = nil;
	self.state = SASessionStateFinished;
}

@end

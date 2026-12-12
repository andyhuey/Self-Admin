//
//  SessionEngine.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//
//  Runs one session: the trial progression, click counting and the session
//  deadline, with no UI. The trial window forwards the subject's input
//  (choose, click) and a once-a-second tick here, and redraws itself when
//  the delegate is told the state changed.
//

#import <Foundation/Foundation.h>
#import "Constants.h"
@class SelfAdminModel;
@class SessionEngine;

typedef NS_ENUM(NSInteger, SASessionState) {
	SASessionStateNotStarted,
	SASessionStateChoosing,		// waiting for the subject to pick an option
	SASessionStateResponding,	// counting clicks toward the current target
	SASessionStateFinished,		// all trials done, or time ran out; all input is ignored
};

// Returns the current time. Tests pass their own clock; the app uses real time.
typedef NSDate * _Nonnull (^SAClock)(void);

NS_ASSUME_NONNULL_BEGIN

@protocol SessionEngineDelegate <NSObject>
// Called after every state change, including the last one (to Finished).
-(void) sessionEngineDidChangeState: (SessionEngine *)engine;
@optional
// Called for every click that counts, before any state change it causes.
-(void) sessionEngineDidCountClick: (SessionEngine *)engine;
@end

@interface SessionEngine : NSObject

-(instancetype) initWithModel: (SelfAdminModel *)model clock: (nullable SAClock)clock NS_DESIGNATED_INITIALIZER;
-(instancetype) initWithModel: (SelfAdminModel *)model;
-(instancetype) init NS_UNAVAILABLE;

@property (nonatomic, weak, nullable) id<SessionEngineDelegate> delegate;
@property (nonatomic, readonly) SelfAdminModel *model;

@property (nonatomic, readonly) SASessionState state;
@property (nonatomic, readonly, getter=isRunning) BOOL running;	// Choosing or Responding
@property (nonatomic, readonly) BOOL didTimeOut;				// endReason == TimedOut
@property (nonatomic, readonly) SASessionEndReason endReason;

// The trial in progress, counting from 0. Equals numberOfTrials once all are done.
@property (nonatomic, readonly) NSInteger currentTrialIndex;
// The option chosen for the trial in progress (SAOptionNone while choosing).
@property (nonatomic, readonly) SAOption currentOption;
@property (nonatomic, readonly) NSInteger targetClicks;
@property (nonatomic, readonly) NSInteger clickCount;

// Seconds left before the deadline (never negative; the full length before start).
@property (nonatomic, readonly) NSTimeInterval timeRemaining;

// How many times this option has been chosen so far, including a choice
// whose clicks are still in progress. This is also the option's position in
// the shared PR list, and the image number shown while choosing.
-(NSInteger) choicesMadeForOption: (SAOption)option;

// Inputs. Each is ignored unless the engine is in the state it applies to.
-(void) start;							// NotStarted -> Choosing
-(void) choose: (SAOption)option;		// Choosing -> Responding
-(void) click;							// Responding -> Choosing, or Finished after the last trial
-(void) tick;							// any running state -> Finished once the deadline has passed
-(void) stop;							// any running state -> Finished now (the operator quit)

@end

NS_ASSUME_NONNULL_END

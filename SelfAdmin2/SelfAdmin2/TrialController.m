//
//  TrialController.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "TrialController.h"
#import "Constants.h"
#import "SelfAdminModel.h"
#import "TrialData.h"
#import "TrialWindowView.h"

@interface TrialController ()

@property (nonatomic, strong) IBOutlet NSWindow *trialWindow;
@property (nonatomic, weak) IBOutlet TrialWindowView *trWinView;

@property (nonatomic, weak) IBOutlet NSImageView *drugImageView;
@property (nonatomic, weak) IBOutlet NSImageView *moneyImageView;

@property (nonatomic, weak) IBOutlet NSButton *beginButton;
@property (nonatomic, weak) IBOutlet NSButton *drugButton;
@property (nonatomic, weak) IBOutlet NSButton *moneyButton;

@property (nonatomic, weak) IBOutlet NSTextField *instructionFld;
@property (nonatomic, weak) IBOutlet NSTextField *timeRemFld;
@property (nonatomic, weak) IBOutlet NSTextField *trialNoFld;

@end

@implementation TrialController {
	NSDate *sessionStartTime;
	NSDate *sessionTimeoutTime;
	NSTimer *sessionTimer;
	BOOL didSessionTimeout;

	NSInteger currentTrialNo;		// this is incremented with every trial
	NSInteger drugIndex;			// these two are incremented with every drug or money trial
	NSInteger moneyIndex;
	BOOL countClicks;
	NSInteger currTargetClicks;		// this is the target # of clicks for the current trial
	NSInteger clickCounter;			// this is the counter for the current trial

	NSDate *latencyStartTime;
	NSDate *trialStartTime;
}

-(void) awakeFromNib {
	[self showBeginScreen:YES];
	countClicks = NO;
}

-(void) showTrialWindow {
	// this should be called from the setup controller,
	// to pass control to the trial controller.
	[self.trialWindow makeKeyAndOrderFront: self];

	[self.drugButton setTitle: self.saModel.label1];
	[self.moneyButton setTitle: self.saModel.label2];
	[self.drugButton sizeToFit];
	[self.moneyButton sizeToFit];
	[self.trialNoFld setHidden:YES];
}

-(void)showBeginScreen:(BOOL)isBegin {
	// we only see this screen once, when we first start the process
	[self.beginButton setHidden: !isBegin];

	[self.drugImageView setHidden:isBegin];
	[self.moneyImageView setHidden:isBegin];
	[self.drugButton setHidden:isBegin];
	[self.moneyButton setHidden:isBegin];
	[self.instructionFld setHidden:isBegin];
	[self.timeRemFld setHidden:isBegin];

	[self.trialNoFld setHidden:YES];
}

-(void)showTrialScreen:(SAOption)choice {
	// hide the pictures and buttons
	[self.drugImageView setHidden:YES];
	[self.moneyImageView setHidden:YES];
	[self.drugButton setHidden:YES];
	[self.moneyButton setHidden:YES];

	// show the trial # and instructions
	[self.trialNoFld setHidden:NO];
	self.trialNoFld.stringValue = [NSString stringWithFormat:@"Trial # %ld", (long)(currentTrialNo+1)];

	NSString *label = (choice == SAOptionDrug) ? self.saModel.label1 : self.saModel.label2;
	self.instructionFld.stringValue = [NSString stringWithFormat: TrialInstructionMsg, label];
}

-(void) showImageForOption:(SAOption)option index:(NSInteger)index inView:(NSImageView *)view {
	NSString *path = [self.saModel imagePathForOption:option index:index];
	view.image = path ? [[NSImage alloc] initWithContentsOfFile:path] : nil;
}

-(void) startTrialChoice {
	self.instructionFld.stringValue =
		[NSString stringWithFormat: ChoiceInstructionMsg, self.saModel.label1, self.saModel.label2];

	// show the images
	[self showImageForOption:SAOptionDrug index:drugIndex inView:self.drugImageView];
	[self showImageForOption:SAOptionMoney index:moneyIndex inView:self.moneyImageView];

	// start latency timer for trial
	latencyStartTime = [NSDate date];
}

-(void) endTrialChoice:(SAOption)choice {
	// end latency timer for current trial
	NSTimeInterval timeElapsed = -[latencyStartTime timeIntervalSinceNow];
	TrialData *td = self.saModel.trialList[currentTrialNo];
	td.latency = lround(timeElapsed);
	td.option = choice;
	latencyStartTime = nil;

	// how many clicks?
	if (choice == SAOptionDrug) {
		currTargetClicks = self.saModel.trialList[drugIndex].prValue;
		drugIndex++;
	} else {
		currTargetClicks = self.saModel.trialList[moneyIndex].prValue;
		moneyIndex++;
	}

	// tell the mouse click handler that we care about mouse clicks right now.
	countClicks = YES;

	// start trial timer
	trialStartTime = [NSDate date];
	clickCounter = 0;

	// hide & show appropriate stuff...
	[self showTrialScreen:choice];
}

-(void) endOfSession {
	[sessionTimer invalidate];
	sessionTimer = nil;

	NSString *instFldVal = didSessionTimeout ? @"Session timed out." : @"Session complete.";

	self.saModel.sessionStartTime = sessionStartTime;
	self.saModel.sessionEndTime = [NSDate date];

	NSError *error = nil;
	NSString *fileName = [self.saModel writeResultsToFile:&error];
	if (fileName == nil) {
		fileName = [self saveResultsAfterError:error];
	}
	if (fileName != nil) {
		self.instructionFld.stringValue =
			[NSString stringWithFormat:@"%@\nData written to %@", instFldVal, fileName];
	} else {
		self.instructionFld.stringValue =
			[NSString stringWithFormat:@"%@\nResults were NOT saved.", instFldVal];
	}

	// show the final images: one step per choice earned (completed trial),
	// the same way the images advance during the session
	[self showImageForOption:SAOptionDrug index:self.saModel.choiceCount1 inView:self.drugImageView];
	[self.drugImageView setHidden:NO];
	[self showImageForOption:SAOptionMoney index:self.saModel.choiceCount2 inView:self.moneyImageView];
	[self.moneyImageView setHidden:NO];

	[self.trialNoFld setHidden:YES];

	// open the results file in the default app for text files
	if (fileName != nil) {
		[[NSWorkspace sharedWorkspace] openURL: [NSURL fileURLWithPath: fileName]];
	}
}

// The results file couldn't be written: say why and let the operator pick
// another place, until it's saved or they choose not to save.
// Returns the path written, or nil if they gave up.
-(NSString *) saveResultsAfterError:(NSError *)error {
	while (YES) {
		NSAlert *alert = [[NSAlert alloc] init];
		alert.alertStyle = NSAlertStyleCritical;
		alert.messageText = @"The results file couldn't be saved.";
		alert.informativeText = [NSString stringWithFormat:
			@"%@\n\nChoose another location, or the results from this session will be lost.",
			error.localizedDescription];
		[alert addButtonWithTitle:@"Save As…"];
		[alert addButtonWithTitle:@"Don't Save"];
		if ([alert runModal] != NSAlertFirstButtonReturn) {
			return nil;
		}

		NSSavePanel *panel = [NSSavePanel savePanel];
		panel.nameFieldStringValue = [self.saModel resultsFileName];
		if ([panel runModal] != NSModalResponseOK) {
			continue;	// back to the alert
		}
		NSString *path = panel.URL.path;
		NSError *saveError = nil;
		if ([self.saModel writeReportToPath:path error:&saveError]) {
			return path;
		}
		error = saveError;
	}
}

-(void) endCurrentTrial {
	// end trial timer
	NSTimeInterval timeElapsed = -[trialStartTime timeIntervalSinceNow];
	trialStartTime = nil;

	// save data
	TrialData *td = self.saModel.trialList[currentTrialNo];
	td.rateOfResponse = @((float)(clickCounter / timeElapsed));
	td.clickCount = clickCounter;

	currentTrialNo++;

	// if this was the last trial, go to summary screen, else start next trial
	if (currentTrialNo >= self.saModel.numberOfTrials) {
		[self endOfSession];
	} else {
		[self showBeginScreen:NO];
		[self startTrialChoice];
	}
}

-(void) handleMouseClick {
	if (countClicks) {
		clickCounter++;
		NSBeep();
		if (clickCounter >= currTargetClicks) {
			countClicks = NO;	// stop counting
			[self endCurrentTrial];
		}
	}
}

-(void) sessionTimerMethod:(NSTimer *)timer {
	NSTimeInterval timeLeft = [sessionTimeoutTime timeIntervalSinceNow];
	// is time up?
	if (timeLeft <= 0) {
		// if so, invalidate timer and end session.
		[sessionTimer invalidate];
		sessionTimer = nil;
		didSessionTimeout = YES;
		[self endOfSession];
	} else {
		// update timeRemFld countdown
		NSInteger totSeconds = (NSInteger)timeLeft;
		self.timeRemFld.stringValue =
			[NSString stringWithFormat: TimeRemMsg, (long)(totSeconds / 60), (long)(totSeconds % 60)];
	}
}

-(void) startSession {
	// start session timer
	didSessionTimeout = NO;
	sessionStartTime = [NSDate date];
	sessionTimeoutTime = [NSDate dateWithTimeIntervalSinceNow: (self.saModel.sessionLength * 60)];
	sessionTimer = [NSTimer scheduledTimerWithTimeInterval: 1
													target: self
												  selector: @selector(sessionTimerMethod:)
												  userInfo: nil
												   repeats: YES];

	// first trial
	currentTrialNo = 0;
	drugIndex = 0;
	moneyIndex = 0;
	countClicks = NO;
}

-(IBAction) beginButtonPressed:(id)sender {
	[self showBeginScreen:NO];
	[self startSession];
	[self startTrialChoice];
}

-(IBAction) drugButtonPressed:(id)sender {
	[self endTrialChoice:SAOptionDrug];
}

-(IBAction) moneyButtonPressed:(id)sender {
	[self endTrialChoice:SAOptionMoney];
}

@end

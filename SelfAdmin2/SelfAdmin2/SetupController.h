//
//  SetupController.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>

// Runs the setup window: session settings, then the progressive-ratio list.
// Data source and delegate of the PR table.
@interface SetupController : NSObject <NSTableViewDataSource, NSTableViewDelegate>

-(IBAction) sessionLengthValueChanged:(id)sender;
-(IBAction) numberOfTrialsValueChanged:(id)sender;

-(IBAction) cancelButtonPressed:(id)sender;
-(IBAction) nextButtonPressed:(id)sender;
-(IBAction) okButtonPressed:(id)sender;

@end

//
//  SelfAdminAppDelegate.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/5/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class SetupController;

@interface SelfAdminAppDelegate : NSObject <NSApplicationDelegate> {
    IBOutlet NSWindow *window;
	IBOutlet SetupController *setupCtrl;
}

//@property (assign) IBOutlet NSWindow *window;

-(SetupController *) setupCtrl;
-(void) setSetupCtrl:(SetupController *) setupCtrl;

@end

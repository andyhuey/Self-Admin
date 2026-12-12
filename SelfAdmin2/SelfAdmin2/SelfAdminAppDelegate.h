//
//  SelfAdminAppDelegate.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/5/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class SetupController;

@interface SelfAdminAppDelegate : NSObject <NSApplicationDelegate>

@property (nonatomic, strong) IBOutlet NSWindow *window;
@property (nonatomic, weak) IBOutlet SetupController *setupCtrl;

@end

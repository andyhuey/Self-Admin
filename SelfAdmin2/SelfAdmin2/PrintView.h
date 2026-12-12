//
//  PrintView.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/27/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>

// Used only to print the results report.
@interface PrintView : NSDocument

-(void) printResults: (NSString *) rptData;

@end

//
//  PrintView.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/27/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>


@interface PrintView : NSDocument {
	
}

-(void) printResults: (NSString *) rptData;

@end

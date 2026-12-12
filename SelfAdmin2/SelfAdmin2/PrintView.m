//
//  PrintView.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/27/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "PrintView.h"

static NSString * const PrintTitle = @"Self-Admin Test Results";

@implementation PrintView {
	NSAttributedString *asRptData;
}

- (NSView *)printableView
{
	// 480 pixels wide seems like a good width for printing text
	NSTextView *printView = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 480, 200)];
	[printView setVerticallyResizable:YES];
	[printView setHorizontallyResizable:NO];

	NSTextStorage *storage = [printView textStorage];
	[storage beginEditing];

	// title, a couple of returns, then the report
	NSDictionary *titleAttr = @{ NSFontAttributeName: [NSFont boldSystemFontOfSize:14] };
	[storage appendAttributedString:[[NSAttributedString alloc] initWithString:PrintTitle
																	attributes:titleAttr]];
	[storage appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n\n"]];
	[storage appendAttributedString:asRptData];

	[printView setAlignment:NSTextAlignmentCenter range:NSMakeRange(0, PrintTitle.length)];

	[storage endEditing];

	[printView sizeToFit];
	return printView;
}

-(void) printResults: (NSString *) rptData {
	// fixed-width font
	NSFont *font = [NSFont fontWithName:@"Menlo-Regular" size:14.0];
	asRptData = [[NSAttributedString alloc] initWithString:rptData
												attributes:@{ NSFontAttributeName: font }];

	// scale the view to fit the page without centering it.
	[[self printInfo] setHorizontalPagination:NSPrintingPaginationModeFit];
	[[self printInfo] setHorizontallyCentered:NO];
	[[self printInfo] setVerticallyCentered:NO];

	NSPrintOperation *printOperation =
		[NSPrintOperation printOperationWithView:[self printableView] printInfo:[self printInfo]];
	[printOperation runOperation];
}

@end

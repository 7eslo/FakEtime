#import <Foundation/Foundation.h>
#import <substrate.h>

%hook NSDate

+ (instancetype)date {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
    [formatter setTimeZone:[NSTimeZone timeZoneWithName:@"Asia/Baghdad"]];
    // تاريخ متقدم بيوم واحد من اليوم (2026-07-06) => 2026-07-07
    NSDate *fakeDate = [formatter dateFromString:@"2026-07-07 12:00:00"];
    return fakeDate;
}

+ (instancetype)now {
    return [%c(NSDate) date];
}

+ (NSTimeInterval)timeIntervalSinceReferenceDate {
    return [[%c(NSDate) date] timeIntervalSinceReferenceDate];
}

%end

#include <sys/time.h>
%hookf(int, gettimeofday, struct timeval *tv, void *tz) {
    int orig = %orig;
    if (tv) {
        NSDate *fake = [%c(NSDate) date];
        tv->tv_sec = (long)[fake timeIntervalSince1970];
        tv->tv_usec = 0;
    }
    return orig;
}

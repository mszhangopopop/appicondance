#import "AxsMotion.h"
#import "AxsMotionData.h"
#import <math.h>
#import <string.h>

static void AxsSampleMotionFrame(double frame, AxsMotionSample *sample) {
    double clamped = frame < 0.0 ? 0.0 : frame;
    if (clamped > 419.0) {
        clamped = 419.0;
    }
    NSInteger index = (NSInteger)clamped;
    NSInteger nextIndex = index < 418 ? index : 418;
    double fraction = clamped - (double)(NSInteger)clamped;
    const int16_t *current = AxsMotionFrames[index];
    const int16_t *next = AxsMotionFrames[nextIndex + 1];
    double *values = (double *)sample;
    for (NSInteger i = 0; i < 36; i++) {
        values[i] = ((double)current[i] + ((double)next[i] - (double)current[i]) * fraction) / 10000.0;
    }
    sample->ballAlpha = ((double)current[36] + ((double)next[36] - (double)current[36]) * fraction) / 10000.0;
}

void AxsSampleMotionAtTime(double time, AxsMotionSample *sample) {
    double wrapped = fmod(time, 16.8);
    if (wrapped < 0.0) {
        wrapped += 16.8;
    }
    AxsMotionSample current;
    AxsSampleMotionFrame(wrapped / 0.04, &current);
    if (wrapped <= 16.6) {
        memcpy(sample, &current, sizeof(AxsMotionSample));
        return;
    }
    double progress = (wrapped - 16.6) / 0.2;
    if (progress < 0.0) {
        progress = 0.0;
    }
    if (progress > 1.0) {
        progress = 1.0;
    }
    double eased = progress * progress * (3.0 - 2.0 * progress);
    AxsMotionSample first;
    AxsSampleMotionFrame(0.0, &first);
    double *values = (double *)sample;
    double *currentValues = (double *)&current;
    double *firstValues = (double *)&first;
    for (NSInteger i = 0; i < 34; i++) {
        values[i] = currentValues[i] + (firstValues[i] - currentValues[i]) * eased;
    }
    if (current.ballAlpha >= 0.05) {
        values[34] = currentValues[34] + (firstValues[34] - currentValues[34]) * eased;
        values[35] = currentValues[35] + (firstValues[35] - currentValues[35]) * eased;
    } else {
        values[34] = firstValues[34];
        values[35] = firstValues[35];
    }
    sample->ballAlpha = current.ballAlpha + (first.ballAlpha - current.ballAlpha) * eased;
}

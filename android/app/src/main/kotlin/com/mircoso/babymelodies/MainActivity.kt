package com.mircoso.babymelodies

import com.ryanheise.audioservice.AudioServiceActivity

// AudioServiceActivity shares the Flutter engine with the audio_service
// foreground service, so playback survives when the activity is closed.
class MainActivity : AudioServiceActivity()

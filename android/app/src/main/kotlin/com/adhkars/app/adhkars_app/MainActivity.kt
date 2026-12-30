package com.adhkars.app.adhkars_app

import com.ryanheise.audioservice.AudioServiceFragmentActivity
import androidx.activity.enableEdgeToEdge
import android.os.Bundle

class MainActivity : AudioServiceFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }
}

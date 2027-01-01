package com.voyzer.daycount.receivers

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.glance.appwidget.updateAll
import com.voyzer.daycount.widgets.DayCountWidget
import com.voyzer.daycount.widgets.WidgetRefreshScheduler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class SystemEventsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val pending = goAsync()
        CoroutineScope(Dispatchers.Default).launch {
            try {
                DayCountWidget().updateAll(context)
                WidgetRefreshScheduler.scheduleNextMidnight(context)
                WidgetRefreshScheduler.ensurePeriodicWork(context)
            } finally {
                pending.finish()
            }
        }
    }
}

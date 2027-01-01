package com.voyzer.daycount.workers

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import com.voyzer.daycount.widgets.DayCountWidget
import com.voyzer.daycount.widgets.WidgetRefreshScheduler

class WidgetRefreshWorker(
    appContext: Context,
    workerParams: WorkerParameters,
) : CoroutineWorker(appContext, workerParams) {

    override suspend fun doWork(): Result {
        DayCountWidget.updateAllStyles(applicationContext)
        WidgetRefreshScheduler.scheduleNextMidnight(applicationContext)
        return Result.success()
    }
}

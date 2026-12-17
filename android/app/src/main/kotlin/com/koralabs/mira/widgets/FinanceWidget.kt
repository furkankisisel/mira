package com.koralabs.mira.widgets

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.LocalSize
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.provideContent
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import com.koralabs.mira.R
import java.text.NumberFormat
import kotlin.math.abs

/** Today's balance with what came in and went out. */
class FinanceWidget : GlanceAppWidget() {
    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { widgetScope().Content() }
    }

    /** Yesterday's numbers are not today's: a new day starts at zero. */
    private fun WidgetScope.amount(key: String): Double =
        if (stored("finance_date") == today.toString()) stored(key).toDoubleOrNull() ?: 0.0 else 0.0

    private fun WidgetScope.money(value: Double, sign: String): String {
        val format = NumberFormat.getNumberInstance(strings.resources.configuration.locales[0])
        format.maximumFractionDigits = 2
        return sign + stored("finance_currency") + format.format(abs(value))
    }

    @Composable
    private fun WidgetScope.Content() {
        val balance = amount("finance_balance")
        val text = money(balance, if (balance < 0) "-" else "")
        WidgetSurface(colors.surface, "finance", padding = 0.dp) {
            Picture(LocalSize.current.height.value, null) {
                themeSky(world.skyTop, world.skyBottom, colors.isDark)
                light(w * .84f, h * .17f, h * .07f)
                ridges(world, .62f)
                for ((x, size) in listOf(.9f to .24f, .78f to .16f)) {
                    plant(world.plant, w * x, groundAt(w * x, .62f) + 3, h * size)
                }
            }
            Column(modifier = GlanceModifier.fillMaxSize().padding(12.dp)) {
                Label(
                    string(R.string.widget_today),
                    14.sp,
                    colors.text,
                    weight = FontWeight.Medium,
                )
                Label(
                    text,
                    if (text.length > 8) 20.sp else 26.sp,
                    colors.text,
                    weight = FontWeight.Bold,
                )
                Spacer(GlanceModifier.defaultWeight())
                Flow(
                    R.drawable.widget_up,
                    money(amount("finance_income"), "+"),
                    colors.income,
                    string(R.string.widget_income),
                )
                Spacer(GlanceModifier.height(6.dp))
                Flow(
                    R.drawable.widget_down,
                    money(amount("finance_expense"), "-"),
                    colors.expense,
                    string(R.string.widget_expense),
                )
            }
        }
    }

    @Composable
    private fun WidgetScope.Flow(icon: Int, amount: String, color: Color, name: String) {
        Row(
            modifier = GlanceModifier
                .fillMaxWidth()
                .rounded(colors.surface, 12.dp)
                .padding(horizontal = 10.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(icon, 16.dp, color, name)
            Spacer(GlanceModifier.width(6.dp))
            Label(amount, 14.sp, color, GlanceModifier.defaultWeight(), FontWeight.Medium)
        }
    }
}

class FinanceWidgetReceiver : MiraWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = FinanceWidget()
}

{% docs engagement_rate_pct %}
Engagement rate as a percentage (5.0 = 5%): (likes + comments) / views * 100.
At a grouped grain it is (sum of likes + sum of comments) / sum of views, a
view-weighted rate. To re-aggregate it, divide the summed components; never
average this column. Unrounded. NULL when views is 0.
{% enddocs %}

{% docs like_rate_pct %}
Like rate as a percentage: likes / views * 100. At a grouped grain:
sum of likes / sum of views. Never average this column. Unrounded.
{% enddocs %}

{% docs positive_sentiment_pct %}
Share of rated sample comments that are Positive, as a percentage:
positive comments / rated comments * 100. At a grouped grain: sum of positive /
sum of rated. Never average this column. NULL when there are no rated comments.
{% enddocs %}

{% docs rated_comments %}
Number of sample comments with a valid sentiment score (Positive, Neutral or
Negative). This is the denominator of positive_sentiment_pct. It counts the
comments in comments.csv, not YouTube's total comment count (see comment_count).
{% enddocs %}

{% docs positive_comments %}
Number of sample comments scored Positive (source score 2).
{% enddocs %}

{% docs comment_count %}
Total comments on the video as reported by YouTube at export time.
{% enddocs %}

{% docs category_name %}
Category of the video: the search keyword it was collected with. A video found
by several keywords is kept once, under the alphabetically first keyword.
{% enddocs %}

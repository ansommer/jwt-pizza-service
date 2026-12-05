# Incident: YYYY-MM-DD HH-mm-ss

## Summary

```md
Between the hour of 16:57 UTC and 18:25 UTC (9:57 MST and 11:25 MST) on December 4th, 2026, 2 users encountered failure to order pizzas from the pizza factory. The event was triggered by a chaos monkey at 16:57 UTC. The chaos monkey injected a failure into an order request, causing the service to return HTTP 500.

The event was detected by the Grafana error logs alert system. The team started working on the event by inspecting the log response body and following the instructions. This low severity incident affected 22% of users.
```

## Detection

```md
This incident was detected when the logs-errors was triggered and software engineer Amelia was emailed. It took her a while to see the email because she was sleep deprived and accidentally fell asleep.

Our alert system is also too loose and was notifying about false alarms. Amelia has taken action to tighten our alerts to only real problems.
```

## Impact

```md
**EXAMPLE**:

For 1 hour and 28 minutes between 16:57 UTC and 18:25 UTC on 12/04/2026, {SUMMARY OF INCIDENT} our users experienced this incident.

This incident affected 2 customers 22% OF jwt pizza users, who experienced failure when trying to order pizzas.

0 support tickets and 0 social media posts were submitted.
```

## Timeline

```md
All times are UTC.

- _16:57_ - Chaos Monkey injects failure
- _16:57_ - Grafana Pizza failure alert was sent to Amelia
- _18:08_ - Amelia sees alert and begins investigating
- _18:23_ - Chaos Monkey injects 2nd failure
- _18:23_ - Grafana Pizza failure alert was sent to Amelia
- _18:25_ - Amelia identifies chaos monkey issues and clicks on appropriate link to stop chaos
- _18:29_ - Grafana Pizza failure alert marked as resolved
```

## Response

```md
After receiving an email at 16:57 UTC, Amelia came online at 18:08 UTC in Grafana.

This engineer accidentally fell asleep while she was supposed to be monitoring and took a while to respond.
```

## Root cause

```md
The factory's chaos monkey deliberately failed the order fulfillment request with HTTP 500. The pizza service received that failure, so the affected orders could not be fulfilled. This was a simulated factory-side failure; the logs do not indicate a bug in the pizza service.
```

## Resolution

```md
By following the link provided in the error response body, the chaos was stopped and the system returned to normal.
```

## Prevention

```md
This same root cause has not caused any other incidents.
```

## Action items

```md
1. Tighten alerts so our email isn't overwhelmed by false alerts (responsibility: Amelia)
2. Don't initiate chaos (responsibility: Amelia)
```

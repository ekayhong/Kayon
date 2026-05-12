namespace Kayon.Api.Logging;

[ProviderAlias("InMemory")]
public sealed class InMemoryLoggerProvider(InMemoryLogSink sink) : ILoggerProvider
{
    public ILogger CreateLogger(string categoryName) => new InMemoryLogger(sink, categoryName);
    public void Dispose() { }
}

internal sealed class InMemoryLogger(InMemoryLogSink sink, string category) : ILogger
{
    public IDisposable? BeginScope<TState>(TState state) where TState : notnull => null;
    public bool IsEnabled(LogLevel level) => level >= LogLevel.Information;

    public void Log<TState>(LogLevel level, EventId eventId, TState state,
        Exception? exception, Func<TState, Exception?, string> formatter)
    {
        if (!IsEnabled(level)) return;

        sink.Add(new LogEntry(
            DateTimeOffset.UtcNow,
            level.ToString(),
            formatter(state, exception),
            category,
            exception?.ToString()));
    }
}

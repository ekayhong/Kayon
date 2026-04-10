using System.Collections.Concurrent;

namespace Kayon.Api.Logging;

public record LogEntry(
    DateTimeOffset Timestamp,
    string Level,
    string Message,
    string? Category,
    string? Exception);

/// <summary>
/// Ring buffer thread-safe — conserve les N derniers logs en mémoire.
/// </summary>
public sealed class InMemoryLogSink
{
    private const int MaxEntries = 1000;
    private readonly ConcurrentQueue<LogEntry> _queue = new();

    public void Add(LogEntry entry)
    {
        _queue.Enqueue(entry);
        while (_queue.Count > MaxEntries)
            _queue.TryDequeue(out _);
    }

    public IReadOnlyList<LogEntry> GetLast(int count)
    {
        var all = _queue.ToArray();
        return all.Skip(Math.Max(0, all.Length - count)).Reverse().ToList();
    }
}

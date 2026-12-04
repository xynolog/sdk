namespace Xynolog.Control;

/// <summary>
/// A method of the launcher's control API: a request whose params are a <typeparamref name="TParams"/>, answered with a
/// <typeparamref name="TResult"/>. Each is a property of <see cref="ControlMethods"/>.
/// </summary>
/// <param name="Name">The method as a request names it.</param>
/// <param name="Exclusive">Whether a request of it waits for every other exclusive request to end, and holds the others off until it does.</param>
/// <param name="Sends">The notifications a request of it may send besides progress, which any may.</param>
/// <param name="ParamsSchema">The <c>$id</c> of the schema a request's params are read against: a key of <see cref="SchemaTexts.ControlSchemas"/>.</param>
/// <param name="ResultSchema">The <c>$id</c> of the schema its result is read against.</param>
public sealed record ControlMethod<TParams, TResult>(string Name, bool Exclusive, IReadOnlyList<string> Sends, string ParamsSchema, string ResultSchema);

/// <summary>
/// A notification of the launcher's control API, whose params are a <typeparamref name="TParams"/>. Each is a
/// property of <see cref="ControlMethods"/>.
/// </summary>
/// <param name="Name">The notification as its message names it.</param>
/// <param name="From">Who sends it.</param>
/// <param name="ParamsSchema">The <c>$id</c> of the schema its params are read against: a key of <see cref="SchemaTexts.ControlSchemas"/>.</param>
public sealed record ControlNotification<TParams>(string Name, Xynolog.Types.ControlSender From, string ParamsSchema);

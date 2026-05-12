using Kayon.Api.Models;

namespace Kayon.Api.Services;

public sealed class UserTablePreferenceConcurrencyException : Exception
{
    public UserTablePreference CurrentPreference { get; }

    public UserTablePreferenceConcurrencyException(UserTablePreference currentPreference)
        : base("Preference has been updated on another device.")
    {
        CurrentPreference = currentPreference;
    }
}

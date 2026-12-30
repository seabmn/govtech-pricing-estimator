using System;

namespace Pricing.Domain.Exceptions;

public class DuplicateTitleException : DomainException
{
    public string SuggestedTitle { get; }

    public DuplicateTitleException(string message, string suggestedTitle) : base(message, 409)
    {
        SuggestedTitle = suggestedTitle;
    }
}

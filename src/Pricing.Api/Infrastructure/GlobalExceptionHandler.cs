using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Pricing.Domain.Exceptions;

namespace Pricing.Api.Infrastructure;

public class GlobalExceptionHandler : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext httpContext, Exception exception, CancellationToken cancellationToken)
    {
        ProblemDetails problemDetails;
        int statusCode;

        if (exception is DbUpdateConcurrencyException)
        {
            statusCode = StatusCodes.Status409Conflict;
            problemDetails = new ProblemDetails
            {
                Status = statusCode,
                Title = "Concurrency Conflict",
                Detail = "The resource has been modified by another user."
            };
        }
        else if (exception is DuplicateTitleException duplicateTitleException)
        {
            statusCode = StatusCodes.Status409Conflict;
            problemDetails = new ProblemDetails
            {
                Status = statusCode,
                Title = "Conflict",
                Detail = duplicateTitleException.Message
            };
            problemDetails.Extensions["suggestedTitle"] = duplicateTitleException.SuggestedTitle;
        }
        else if (exception is DomainException domainException)
        {
            statusCode = domainException.StatusCode;
            problemDetails = new ProblemDetails
            {
                Status = statusCode,
                Title = "Domain Error",
                Detail = domainException.Message
            };
        }
        else
        {
            return false;
        }

        httpContext.Response.StatusCode = statusCode;
        await httpContext.Response.WriteAsJsonAsync(problemDetails, options: null, contentType: "application/problem+json", cancellationToken: cancellationToken);
        
        return true;
    }
}


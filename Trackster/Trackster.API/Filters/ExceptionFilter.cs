using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using System.Net;
using Trackster.API.Logging;
using Trackster.Model;

namespace Trackster.API.Filters
{
    public class ExceptionFilter : ExceptionFilterAttribute
    {
        private readonly ILogger<ExceptionFilter> _logger;

        public ExceptionFilter(ILogger<ExceptionFilter> logger)
        {
            _logger = logger;
        }

        public override async Task OnExceptionAsync(ExceptionContext context)
        {
            var http = context.HttpContext;
            using var scope = _logger.BeginScope(RequestDetails.Scope(http));

            switch (context.Exception)
            {
                case ForbiddenException:
                    // Expected: someone tried something they aren't allowed to
                    _logger.LogWarning("Forbidden: {Message}", context.Exception.Message);
                    context.ModelState.AddModelError("userError", context.Exception.Message);
                    http.Response.StatusCode = (int)HttpStatusCode.Forbidden;
                    break;

                case NotFoundException:
                    // Expected: the record asked for doesn't exist (any more)
                    _logger.LogInformation("Not found: {Message}", context.Exception.Message);
                    context.ModelState.AddModelError("userError", context.Exception.Message);
                    http.Response.StatusCode = (int)HttpStatusCode.NotFound;
                    break;
                case UserException:
                    // Expected: invalid input, already reported to the user
                    _logger.LogInformation("Refused: {Message}", context.Exception.Message);
                    context.ModelState.AddModelError("userError", context.Exception.Message);
                    http.Response.StatusCode = (int)HttpStatusCode.BadRequest;
                    break;

                case Microsoft.EntityFrameworkCore.DbUpdateException { InnerException: Microsoft.Data.SqlClient.SqlException { Number: 547 } sql }:
                    // A foreign key refused the change: something still uses the record
                    _logger.LogWarning("Refused by a foreign key: {Message}", sql.Message);
                    context.ModelState.AddModelError("userError", ForeignKeyMessage(sql.Message));
                    http.Response.StatusCode = (int)HttpStatusCode.BadRequest;
                    break;

                default:
                    var body = await RequestDetails.BodyAsync(http.Request);
                    _logger.LogError(context.Exception,
                        "Unhandled {ExceptionType} in {Method} {Path}{Query}: {Message}. Request body: {Body}",
                        context.Exception.GetType().Name, http.Request.Method, http.Request.Path,
                        http.Request.QueryString, context.Exception.Message, body);
                    context.ModelState.AddModelError("ERROR",
                        $"Server side error, please check logs (trace id {http.TraceIdentifier})");
                    http.Response.StatusCode = (int)HttpStatusCode.InternalServerError;
                    break;
            }

            context.Result = new JsonResult(new ErrorResponse
            {
                errors = context.ModelState.Where(x => x.Value!.Errors.Count > 0)
                    .ToDictionary(x => x.Key, y => y.Value!.Errors.Select(z => z.ErrorMessage).ToArray()),
                trace_id = http.TraceIdentifier
            });
            context.ExceptionHandled = true;
        }

        public static string ForeignKeyMessage(string sqlMessage)
        {
            var table = System.Text.RegularExpressions.Regex.Match(sqlMessage, @"table ""(?:\w+\.)?(\w+)""").Groups[1].Value;
            var what = table.Length == 0 ? "other records" : System.Text.RegularExpressions.Regex.Replace(table, "(?<=[a-z])(?=[A-Z])", " ").ToLowerInvariant();
            return sqlMessage.Contains("DELETE statement")
                ? $"This can't be deleted because it's still used ({what}). Remove or change those first."
                : $"This refers to something that doesn't exist ({what}). Refresh and try again.";
        }
    }
}

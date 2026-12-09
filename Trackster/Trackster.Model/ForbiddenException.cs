namespace Trackster.Model
{
    public class ForbiddenException : Exception
    {
        public ForbiddenException(string message = "You're not allowed to do that") :
           base(message)
        { }
    }
}

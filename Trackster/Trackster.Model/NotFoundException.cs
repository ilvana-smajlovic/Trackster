namespace Trackster.Model
{
    // The record a request is about doesn't exist (e.g. GetById, Update or Delete with an unknown id)
    public class NotFoundException : Exception
    {
        public NotFoundException(string message = "Record not found") :
           base(message)
        { }
    }
}

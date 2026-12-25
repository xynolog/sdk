// refused: MarkDeleteCommand(String,List<Instrument>,String,String) has private access in MarkDeleteCommand
// Java makes a model through its builder, never from the text its constructor holds the ids as.
import xynolog.types.MarkDeleteCommand;

class ModelConstructed {
    MarkDeleteCommand command = new MarkDeleteCommand(null, null, "a b", null);
}

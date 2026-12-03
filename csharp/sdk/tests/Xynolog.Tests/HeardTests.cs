using System.Text.Json;
using Xunit;
using Xynolog.Errors;
using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog.Tests;

/// <summary>What a typed read of a channel gives for one thing its transport carried.</summary>
public sealed class HeardTests
{
    /// <summary>A frame, a frame whose payload is not the channel's, and a frame its transport refused.</summary>
    private static Carried[] CarriedOn(string channel) =>
    [
        new ReceivedBusFrame(new BusFrame { Channel = channel, Payload = JsonSerializer.SerializeToElement(new { resourceId = "res-1", annotationId = "ann-1" }) }, default),
        new ReceivedBusFrame(new BusFrame { Channel = channel, Payload = JsonSerializer.SerializeToElement(new { resourceId = 1998 }) }, default),
        new RefusedBusFrame(new FrameRefusal { Channel = channel, Member = "correlationId", Reason = FrameRefusalReason.Malformed }),
    ];

    [Fact]
    public void WhatWasCarriedIsHeardAsATypedReadOfItsChannelGivesIt()
    {
        var channel = BusChannels.BeckonFocus;
        var read = CarriedOn(channel.Name).Select(carried => Bus.Heard(channel, carried)).ToArray();
        Assert.Equal(3, read.Length);
        var delivered = Assert.IsType<Heard<BeckonFocusEvent>.Delivered>(read[0]);
        Assert.Equal(ResourceId.Parse("res-1"), delivered.Frame.Payload.ResourceId);
        Assert.Equal(AnnotationId.Parse("ann-1"), delivered.Frame.Payload.AnnotationId);
        var unread = Assert.IsType<Heard<BeckonFocusEvent>.Refused>(read[1]);
        Assert.Equal(("payload.resourceId", FrameRefusalReason.Malformed), (unread.Refusal.Member, unread.Refusal.Reason));
        var refused = Assert.IsType<Heard<BeckonFocusEvent>.Refused>(read[2]);
        Assert.Equal(("correlationId", FrameRefusalReason.Malformed), (refused.Refusal.Member, refused.Refusal.Reason));
    }

    [Fact]
    public void WhatWasCarriedOnAnotherChannelIsNeverReadAsThisOnes()
    {
        foreach (var carried in CarriedOn(BusChannels.BeckonFocus.Name))
        {
            var elsewhere = Assert.Throws<TransportError>(() => Bus.Heard(BusChannels.BrowseResourceFailed, carried));
            Assert.Equal(TransportErrorCode.Error, elsewhere.Code);
            Assert.Equal("a frame on beckon:focus read as one on browse:resource-failed", elsewhere.Message);
        }
    }
}

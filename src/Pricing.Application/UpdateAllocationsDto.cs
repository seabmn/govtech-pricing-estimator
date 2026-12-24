namespace Pricing.Application;

public class UpdateAllocationsDto
{
    public List<WorkstreamAllocationDto> Allocations { get; set; } = new();
}

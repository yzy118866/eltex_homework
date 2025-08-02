-module(ipv4_parser).
-export([parse_ipv4_header/1]).

-record(ipv4_header, {
    version,
    ihl,
    tos,
    total_len,
    ident,
    flags,
    frag_offset,
    ttl,
    proto,
    checksum,
    src_addr,
    dst_addr
}).

parse_ipv4_header(Data) ->
    case Data of
        <<Version:4, _/binary>> when Version =/= 4 -> error({invalid_version, Version});

        <<Version:4, IHL:4, ToS:8, TotalLen:16,
        Ident:16, Flags:3, FragOffset:13,
        TTL:8, Proto:8, Checksum:16,
        Src1:8, Src2:8, Src3:8, Src4:8,
        Dst1:8, Dst2:8, Dst3:8, Dst4:8>> ->
    
        #ipv4_header{
            version = Version,
            ihl = IHL,
            tos = ToS,
            total_len = TotalLen,
            ident = Ident,
            flags = Flags,
            frag_offset = FragOffset,
            ttl = TTL,
            proto = protocol(Proto),
            checksum = Checksum,
            src_addr = {Src1, Src2, Src3, Src4},
            dst_addr = {Dst1, Dst2, Dst3, Dst4}
        };
        
        _ -> error(invalid_header)
    end.

protocol(6) -> tcp;
protocol(17) -> udp;
protocol(1) -> icmp;
protocol(2) -> igmp;
protocol(_) -> unknown.
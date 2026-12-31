using Test
using ResumableFunctions

struct A
    a::Int
end;
@resumable function (fa::A)(b::Int)
    @yield b+fa.a
end

@test collect(A(1)(2)) == [3]
@test_broken collect(A(1)(2)) isa Vector{Int}

# Julia 1.14 can box a read-only capture in a conditional followed by a loop.
@resumable function (fa::A)()
    a = fa.a
    while true
        if a > 0
            @yield sum(i -> i*a, 1:2)
        end
        for i in 1:2
            @yield i*a
        end
    end
end

@test collect(Iterators.take(A(2)(), 4)) == [6, 2, 4, 6]

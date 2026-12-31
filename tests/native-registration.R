library(libdeflate)

dll = getLoadedDLLs()[["libdeflate"]]
routines = getDLLRegisteredRoutines(dll)[[".Call"]]
arity = vapply(routines, `[[`, integer(1), "numParameters")
expected = c(
  C_alloc_compressor = 1L,
  C_deflate_compress = 2L,
  C_alloc_decompressor = 0L,
  C_deflate_decompress = 3L
)
stopifnot(
  identical(dll[["dynamicLookup"]], FALSE),
  identical(arity[names(expected)], expected)
)

# Registered names must still be rejected when supplied as strings.
by_name = try(.Call("C_alloc_decompressor", PACKAGE = "libdeflate"), silent = TRUE)
stopifnot(inherits(by_name, "try-error"))

input = as.raw(0:255)
decompressor = alloc_decompressor()
for (level in c(0L, 6L, 12L)) {
  compressed = deflate_compress(alloc_compressor(level), input)
  output = deflate_decompress(decompressor, compressed, length(input))
  stopifnot(identical(output, input))
}

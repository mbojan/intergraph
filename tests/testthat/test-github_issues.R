# GitHub issue 1 ----------------------------------------------------------

test_that("NAs are preserved in edge attributes", {
  g <- igraph::make_graph( c(0,1, 1,2, 2,3, 3,4, 4,2)+1, directed=TRUE)
  igraph::E(g)$label <- c(1,2,3,NA,4)
  net <- asNetwork(g)
  expect_true(any( is.na(network::get.edge.attribute(net, "label"))))
  ig <- asIgraph(net)
  expect_true(any( is.na(igraph::edge_attr(ig, "label"))))
} )

test_that("NAs are preserved in vertex attributes", {
  g <- igraph::make_graph( c(0,1, 1,2, 2,3, 3,4, 4,2)+1, directed=TRUE)
  igraph::V(g)$label <- c(1,2,3,NA,4)
  net <- asNetwork(g)
  expect_true(any( is.na(network::get.vertex.attribute(net, "label"))))
  ig <- asIgraph(net)
  expect_true(any( is.na(igraph::vertex_attr(ig, "label"))))
} )



# GitHub issue 5 ----------------------------------------------------------

test_that("list-valued igraph vertex attributes give an error (#5)", {
  g <- igraph::make_graph(~ A --+ B:C)
  igraph::V(g)$x <- list(1:2, 3:4, letters[1:5])
  expect_error(asDF(g), "list-valued vertex attributes are not supported: x")
  expect_error(asNetwork(g), "list-valued vertex")
} )

test_that("list-valued igraph edge attributes give an error (#5)", {
  g <- igraph::make_graph(~ A --+ B:C)
  igraph::E(g)$w <- list(1:2, letters[1:4])
  expect_error(asNetwork(g), "list-valued edge attributes are not supported: w")
  # Even length-1 elements were silently turned into NULLs before
  igraph::E(g)$w <- list(1, 2)
  expect_error(asNetwork(g), "list-valued edge")
} )

test_that("list-valued network vertex attributes give an error (#5)", {
  net <- network::network.initialize(3)
  network::add.edges(net, 1:2, 2:3)
  network::set.vertex.attribute(net, "x", list(1:2, 3:4, letters[1:5]))
  expect_error(asDF(net), "list-valued vertex attributes are not supported: x")
  expect_error(asIgraph(net), "list-valued vertex")
} )

test_that("list-valued network edge attributes give an error (#5)", {
  net <- network::network.initialize(3)
  network::add.edges(net, 1:2, 2:3)
  network::set.edge.attribute(net, "w", list(1:2, letters[1:4]))
  expect_error(
    asIgraph(net),
    "list-valued edge attributes are not supported: w"
  )
} )

test_that("list-valued graph attributes still convert (#5)", {
  g <- igraph::make_ring(3)
  g <- igraph::set_graph_attr(g, "meta", list(a = 1, b = "x"))
  net <- asNetwork(g)
  expect_identical(
    network::get.network.attribute(net, "meta"),
    list(a = 1, b = "x")
  )
} )

test_that("deleted edges are not mistaken for list attributes (#5)", {
  net <- network::network.initialize(3)
  network::add.edges(net, c(1, 2, 3), c(2, 3, 1))
  network::set.edge.attribute(net, "w", c(1, 2, 3))
  network::delete.edges(net, 2)
  g <- asIgraph(net)
  expect_equal(igraph::ecount(g), 2)
  expect_equal(igraph::edge_attr(g, "w"), c(1, 3))
} )



# GitHub issue 31 ---------------------------------------------------------

test_that("asDF() gives no vertices for graphs of order 0 (#31)", {
  g0 <- igraph::make_empty_graph(n = 0)
  expect_equal(nrow(asDF(g0)$vertexes), 0)
  n0 <- network::network.initialize(0)
  expect_equal(nrow(asDF(n0)$vertexes), 0)
} )

test_that("asNetwork() preserves order 0 (#31)", {
  g0 <- igraph::make_empty_graph(n = 0, directed = TRUE)
  net0 <- asNetwork(g0)
  expect_equal(network::network.size(net0), 0)
  expect_true(network::is.directed(net0))
} )

test_that("asIgraph() preserves order 0 (#31)", {
  n0 <- network::network.initialize(0, directed = FALSE)
  g0 <- asIgraph(n0)
  expect_equal(igraph::vcount(g0), 0)
  expect_false(igraph::is_directed(g0))
} )

test_that("Round-trip of a graph of order 0 keeps graph attributes (#31)", {
  g0 <- igraph::make_empty_graph(n = 0)
  g0 <- igraph::set_graph_attr(g0, "foo", 1)
  g1 <- asIgraph(asNetwork(g0))
  expect_equal(igraph::vcount(g1), 0)
  expect_equal(igraph::graph_attr(g1, "foo"), 1)
} )

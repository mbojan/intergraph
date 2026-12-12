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

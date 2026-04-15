<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Sajana Cosmetics</title>
    <!-- FAVICON -->
    <!-- Latest compiled and minified CSS -->
    <link
      href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
      rel="stylesheet"
    />
    

    <!-- Latest compiled JavaScript -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="script.js"></script>
    <link rel="icon" href="favicon.png" />
  </head>
 <style>

* {
  box-sizing: border-box;
  font-family: "Poppins", sans-serif;
}

#main-header {
  position: relative;
  width: 100%;
  height: 100vh;
  overflow: hidden;
}

/* HEADER */
header {
  position: relative;
  height: 100vh;
  overflow: hidden;
  display: grid;
  place-items: center;
  text-align: center;
  color: white;
}

/* VIDEO BACKGROUND */
header video {
  position: absolute;
  width: 100%;
  height: 100%;
  object-fit: cover;
  z-index: -1;
  opacity: 0.8;
}

/* HEADER TEXT */
header h1 {
  position: relative;
  z-index: 1;
  font-size: 3rem;
  padding: 0 20px;
}

/* Navbar */
.custom-navbar {
  background-color: #fff;
  padding: 18px 60px;
  box-shadow: 0 2px 10px rgba(0,0,0,0.08);
}

/* Logo */
.logo {
  font-size: 25px;
  font-weight: 600;
  color: #333 !important;
}

.logo span {
  color: #d16ba5;
}

/* Navigation links */
.nav-links {
  gap: 40px;
}

.nav-links .nav-link {
  color: #333 !important;
  font-size: 20px;
  font-weight: 500;
  transition: 0.3s;
}

.nav-links .nav-link:hover {
  color: #ee77ba !important;
}

.navbar-toggler {
  border: none;
}

.navbar-toggler-icon {
  filter: invert(1);
}

/* Dashboard Grid */
.dashboard {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2%;
  margin: 20px;
}

.grid-container {
  display: grid;
  grid-auto-rows: 200px;
  gap: 20px;
  padding: 40px;

  grid-template-areas:
    "box-1 box-2 box-3"
    "box-4 box-4 box-3"
    "box-4 box-4 box-5";
}

.box {
  padding: 20px;
  border-radius: 12px;
  text-align: center;
  box-shadow: 0 5px 15px rgba(0,0,0,0.1);
}

.box img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  border-radius: 12px;
}

.box-1 { grid-area: box-1; background: rgb(237,225,232); }
.box-2 { grid-area: box-2; background: rgb(237,225,232); }
.box-3 { grid-area: box-3; }
.box-4 { grid-area: box-4; background: rgb(237,225,232); }
.box-5 { grid-area: box-5; background: rgb(237,225,232); }

/* Products Section */
#products {
  background-color: rgb(237,225,232);
  padding: 40px 0;
}

#products h1 {
  text-align: center;
  color: #3a2e35;
  margin: 50px;
}

.products-wrapper {
  position: relative;
}

.scroll_img_products {
  display: flex;
  gap: 30px;
  overflow-x: auto;
  padding: 20px 40px;
  scroll-behavior: smooth;
}

.scroll_img_products::-webkit-scrollbar {
  display: none;
}

.product_block {
  min-width: 300px;
  flex-shrink: 0;
  height: 450px;
  background-color: rgb(237,225,232);
  border-radius: 14px;
}

.scroll_img_products img {
  width: 300px;
  height: 400px;
  object-fit: cover;
  border-radius: 14px;
  box-shadow: 0 10px 25px rgba(0,0,0,0.15);
}

/* Product Card */
.product-card {
  background:#fff;
  border-radius:12px;
  padding:15px;
  text-align:center;
  box-shadow:0 5px 15px rgba(0,0,0,0.08);
  transition:0.3s;
}

.product-card:hover {
  transform: translateY(-5px);
}

.product-card img {
  width:100%;
  height:250px;
  object-fit:cover;
  border-radius:10px;
}

.product-card h5 {
  margin-top:12px;
  font-size:16px;
  font-weight:600;
}

/* Pagination */
.pagination .page-link {
  color:#000;
  border-radius:8px;
  margin:0 4px;
}

.pagination .active .page-link {
  background:#000;
  border-color:#000;
  color:#fff;
}

/* Responsive */
@media (max-width:768px){

  .nav-links{
    display:none;
    position:absolute;
  }

  .hamburger{
    display:block;
  }

}

</style>




  <body>
    <nav class="navbar navbar-expand-lg custom-navbar">
      <div class="container">
        <!-- Logo -->
        <a class="navbar-brand logo" href="#">
          Sajana <span>Cosmetics</span>
        </a>

        <!-- Hamburger -->
  <!-- Hamburger Button -->
      <button
        class="navbar-toggler"
        type="button"
        data-bs-toggle="collapse"
        data-bs-target="#navbarMenu"
      >
        <span class="navbar-toggler-icon"></span>
      </button>

      <!-- Menu -->
      <div class="collapse navbar-collapse" id="navbarMenu">
        <ul class="navbar-nav ms-auto">

          <li class="nav-item">
            <a class="nav-link" href="index.html">Home</a>
          </li>

          <li class="nav-item">
            <a class="nav-link" href="#products=">Shop</a>
          </li>

          <li class="nav-item">
            <a class="nav-link" href="contact.html">Contact</a>
          </li>

          <li class="nav-item">
            <a class="nav-link" href="cart.html">Cart</a>
          </li> 

          <li class="nav-item">
            <a class="nav-link" href="${pageContext.request.contextPath}/signup">
            Register
            </a>
          </li>

          <li class="nav-item">
            <a class="nav-link" href="${pageContext.request.contextPath}/login">
            Login
            </a>
          </li>

        </ul>
      </div>

    </div>
    </nav>

    <!-- Nav without BootStrap -->

    <!-- <nav class="navbar">
      <div class="logo">Sajana <span>Cosmetics</span></div>

      <ul class="nav-links">
        <li><a href="#">Home</a></li>
        <li><a href="#">Shop</a></li>
        <li><a href="#">About</a></li>
        <li><a href="Contact.html">Contact</a></li>
        <li><a href="#">Cart</a></li>
      </ul>
      <div class="hamburger">☰</div>
    </nav> -->

    <!-- Nav ends -->
    <header id="main-header">
      <video autoplay loop muted playsinline>
        <source src="img/front video.mp4" />
      </video>
      <h1>Your Everyday Skin Care Products.</h1>
    </header>

    <!-- <section class="intro" id="home">
      <div class="container grid-2 fade-in">
        <div>
          <h1>
            Our products designed to maintain and improve skin health and
            appearance
          </h1>
          <p>
            Providing clear labeling of ingredients, manufacturing dates, and
            expiry dates helps ensure product safety and transparency.
          </p>
          <a href="#Products" class="btn primary"> Our Products</a>
        </div>
        <img src="front.jpg" class="main-img" />
      </div>
    </section> -->

    <!-- Dashboard starts -->

    <!-- <div class="grid-container">
      <div class="box" style="grid-area: box-1">
        <h2>4,875</h2>
        <p>Happy Customers</p>
      </div>

      <div class="box" style="grid-area: box-2">
        <h3>New Users</h3>
        <h1>7K</h1>
        <span class="green">+10%</span>
      </div>
      <div class="box" style="grid-area: box-3">
        <h3>Natural beauty products made with love and care.</h3>
      </div>
      <div class="box" style="grid-area: box-4">
        <img src="img/dashboard.jpg" alt="main image" />
      </div>
      <div class="box" style="grid-area: box-5">
        <h2>Glow Naturally With Sajana Cosmetics</h2>
        <p>Premium skincare & makeup designed for everyday beauty.</p>
      </div>
    </div> -->

    <!-- HTML -->
    <div class="dashboard">
      <div class="grid-container">
        <div class="box box-1">
          <br />
          <br />
          <h2>4,875</h2>
          <p>Happy Customers</p>
        </div>

        <div class="box box-2">
          <br />
          <h3>New Users</h3>
          <h1>7K</h1>
          <span class="green">+10%</span>
        </div>

        <div class="box box-3">
          <!-- <h3>Natural beauty products made with love and care.</h3> -->
          <img src="img/dash-product.jpg" alt="products" />
        </div>

        <div class="box box-4">
          <img src="img/dashboard.jpg" alt="main image" />
        </div>

        <div class="box box-5">
          <br />
          <br />
          <h2>Glow Naturally With Sajana Cosmetics</h2>
          <p>Premium skincare & makeup designed for everyday beauty.</p>
        </div>
      </div>
    </div>

    <!-- Dashboard ends -->

    <!-- PRODUCTS SECTION -->
    <div id="products">
      <h1>Our Top Selling Products</h1>
      <div class="products-wrapper">
        <div class="scroll_img_products">
          <div class="product_block">
            <div class="img_block">
              <a href="pro1.html">
                <img src="img/pro1.jpg" alt="" width="100%"
              /></a>
              <p>Meiducue</p>
              <div class="cover_img">
                <div class="product_details"></div>
              </div>
            </div>
          </div>
          <div class="product_block">
            <div class="img_block">
              <div class="cover_img">
                <a href="pro2.html">
                  <img src="img/pro2.jpg" alt="" width="100%"
                /></a>
                <p>Pink Ahabha Tonner</p>
                <div class="product_details"></div>
              </div>
            </div>
          </div>
          <div class="product_block">
            <div class="img_block">
              <div class="cover_img">
                <a href="pro3.html">
                  <img src="img/pro3.jpg" alt="" width="100%"
                /></a>
                <p>Shary Tonner</p>
                <div class="product_details"></div>
              </div>
            </div>
          </div>
          <div class="product_block">
            <div class="img_block">
              <div class="cover_img">
                <a href="pro4.html">
                  <img src="img/pro4.jpg" alt="" width="100%"
                /></a>
                <p>Formula Face Serum</p>
                <div class="product_details"></div>
              </div>
            </div>
          </div>
          <div class="product_block">
            <div class="img_block">
              <div class="cover_img">
                <a href="pro5.html">
                  <img src="img/pro5.jpg" alt="" width="100%"
                /></a>
                <p>Elore Face Serum</p>
                <div class="product_details"></div>
              </div>
            </div>
          </div>

          <div class="product_block">
            <div class="img_block">
              <div class="cover_img">
                <a href="pro6.html">
                  <img src="img/pro6.jpg" alt="" width="100%"
                /></a>
                <p>Elore Face Serum</p>
                <div class="product_details"></div>
              </div>
            </div>
          </div>

          <div class="product_block">
            <div class="img_block">
              <div class="cover_img">
                <a href="pro7.html">
                  <img src="img/pro7.jpg" alt="" width="100%"
                /></a>
                <p>Elore Face Serum</p>
                <div class="product_details"></div>
              </div>
            </div>
          </div>
          <div class="product_block">
            <div class="img_block">
              <div class="cover_img">
                <a href="pro8.html">
                  <img src="img/pro8.jpg" alt="" width="100%"
                /></a>
                <p>Elore Face Serum</p>
                <div class="product_details"></div>
              </div>
            </div>
          </div>

          <div class="product_block">
            <div class="img_block">
              <div class="cover_img">
                <a href="pro9.html">
                  <img src="img/pro9.jpg" alt="" width="100%"
                /></a>
                <p>Elore Face Serum</p>
                <div class="product_details"></div>
              </div>
            </div>
          </div>

          <div class="product_block">
            <div class="img_block">
              <div class="cover_img">
                <a href="pro10.html">
                  <img src="img/pro10.jpg" alt="" width="100%"
                /></a>
                <p>Elore Face Serum</p>
                <div class="product_details"></div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>



    <!--  Pagination products -->
      <!-- PRODUCTS -->
<section id="products" class="container mt-5">
<h2 class="text-center mb-4">Our Top Products</h2>

<div class="row g-4">

<!-- Product 1 -->
<div class="col-md-4 col-lg-3 mb-4">
<div class="card product-card">
<a href="product1.html">
<img src="img/Pagi1.jpg" class="card-img-top">
</a>
<div class="card-body text-center">
<h5>Liquid Foundation</h5>
<p>Rs. 2200</p>
<button class="btn btn-dark">Add to Cart</button>
</div>
</div>
</div>

<!-- Product 2 -->
<div class="col-md-4 col-lg-3 mb-4">
<div class="card product-card">
<a href="product2.html"></a>
<img src="img/Pagi2.jpg" class="card-img-top">
<div class="card-body text-center">
<h5>Matte Lipstick</h5>
<p>Rs. 1500</p>
<button class="btn btn-dark" onclick="addToCart()">Add to Cart</button>
</div>
</div>
</div>

<!-- Product 3 -->
<div class="col-md-4 col-lg-3 mb-4">
<div class="card product-card">
<a href="product3.html">
<img src="img/Pagi3.jpg" class="card-img-top">
</a>
<div class="card-body text-center">
<h5>Volume Mascara</h5>
<p>Rs. 1800</p>
<button class="btn btn-dark" onclick="addToCart()">Add to Cart</button>
</div>
</div>
</div>

<!-- Product 4 -->
<div class="col-md-4 col-lg-3 mb-4">
<div class="card product-card">
<a href="product4.html">
<img src="img/Pagi4.jpg" class="card-img-top">
</a>
<div class="card-body text-center">
<h5>Vitamin C Serum</h5>
<p>Rs. 2500</p>
<button class="btn btn-dark" onclick="addToCart()">Add to Cart</button>
</div>
</div>
</div>

<!-- Product 5 -->
<div class="col-md-4 col-lg-3 mb-4">
<div class="card product-card">
<a href="product5.html">
<img src="img/Pagi5.jpg" class="card-img-top">
</a>
<div class="card-body text-center">
<h5>Blush Palette</h5>
<p>Rs. 1700</p>
<button class="btn btn-dark" onclick="addToCart()">Add to Cart</button>
</div>
</div>
</div>
<!-- product 6 -->
<div class="col-md-4 col-lg-3 mb-4">
<div class="card product-card">
<a href="product6.html">
<img src="img/Pagi6.jpg" class="card-img-top">
</a>
<div class="card-body text-center">
<h6>Hand Cream</h6>
<p>Rs. 1400</p>
<button class="btn btn-dark" onclick="addToCart()">Add to Cart</button>
</div>
</div>
</div>
<!-- Product 7 -->
<div class="col-md-4 col-lg-3 mb-4">    
<div class="card product-card">
<a href="product7.html">
<img src="img/Pagi7.jpg" class="card-img-top">
</a>
<div class="card-body text-center">
<h7>Hair Mask</h7>
<p>Rs. 2900</p> 
<button class="btn btn-dark" onclick="addToCart()">Add to Cart</button>
</div>
</div>
</div>
<!-- Product 8 -->
<div class="col-md-4 col-lg-3 mb-4">    
<div class="card product-card">
<a href="product8.html">
<img src="img/Pagi8.jpg" class="card-img-top">
</a>
<div class="card-body text-center">
<h8>Toner</h8>
<p>Rs. 1100</p> 
<button class="btn btn-dark" onclick="addToCart()">Add to Cart</button>
</div>
</div>
</div>
</section>

    <!-- PAGINATION -->
    <!-- <ul class="pagination justify-content-center mt-5" id="pagination">
      <li class="page-item">
        <a class="page-link" href="#" id="prevBtn">Previous</a>
      </li>

      <li class="page-item active">
        <a class="page-link page-number" href="pagi1.html">1</a>
      </li>

      <li class="page-item">
        <a class="page-link page-number" href="pagi2.html">2</a>
      </li>

      <li class="page-item">
        <a class="page-link page-number" href="pagi3.html">3</a>
      </li>

      <li class="page-item">
        <a class="page-link page-number" href="pagi4.html">3</a>
      </li>

      <li class="page-item">
        <a class="page-link" href="#" id="nextBtn">Next</a>
      </li>
    </ul> -->


<ul class="pagination justify-content-center">
  <!-- Previous button disabled -->
  <li class="page-item disabled">
    <a class="page-link">&laquo;</a>
  </li>

  <!-- Page numbers -->
  <li class="page-item active">
    <a class="page-link" href="index.html">1</a>
  </li>
  <li class="page-item">
    <a class="page-link" href="pagi1.html">2</a>
  </li>
  <li class="page-item">
    <a class="page-link" href="pagi2.html">3</a>
  </li>

  <!-- Next button -->
  <li class="page-item">
    <a class="page-link" href="pagi1.html">&raquo;</a>
  </li>
</ul>

    <!-- Pagination Ends -->

    <footer class="bg-dark text-white text-center p-3 mt-5">
      <h2>Contact Us</h2>
      <br /><br />
      <p>
        Sajana Cosmetics <br /><br />
        Kathmandu, Nepal <br /><br />
        Email: contact@sajanacosmetics.com <br /><br />
        Phone: +977-9800000000
      </p>

      <p>&copy; 2026 Sajana Cosmetics. All rights reserved.</p>
    </footer>
  </body>
</html>
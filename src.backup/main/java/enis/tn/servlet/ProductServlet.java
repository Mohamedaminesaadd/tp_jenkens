
package enis.tn.servlet;

import enis.tn.dao.ProductDAO;
import enis.tn.model.Product;
import enis.tn.util.DatabaseInitializer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/products")
public class ProductServlet extends HttpServlet {

    private ProductDAO productDAO;

    @Override
    public void init() throws ServletException {
        productDAO = new ProductDAO();

        // Initialize database and create table
        DatabaseInitializer.initialize();
    }

    // Display all products
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        List<Product> products = productDAO.getAllProducts();

        request.setAttribute("products", products);

        request.getRequestDispatcher("/products.jsp")
                .forward(request, response);
    }

    // Add a new product
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        try {
            String name = request.getParameter("name");
            double price = Double.parseDouble(
                    request.getParameter("price"));
            int quantity = Integer.parseInt(
                    request.getParameter("quantity"));

            if (name == null || name.isBlank()
                    || price < 0 || quantity < 0) {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Invalid product information"
                );
                return;
            }

            Product product = new Product(
                    name.trim(),
                    price,
                    quantity
            );

            productDAO.addProduct(product);

            response.sendRedirect(
                    request.getContextPath() + "/products"
            );

        } catch (NumberFormatException e) {
            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Price and quantity must be valid numbers"
            );
        }
    }
}

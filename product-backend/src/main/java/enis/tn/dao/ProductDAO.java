
package enis.tn.dao;

import enis.tn.model.Product;
import enis.tn.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProductDAO {

    // CREATE: Add a product
    public void addProduct(Product product) {

        String sql = """
            INSERT INTO PRODUCTS (NAME, PRICE, QUANTITY)
            VALUES (?, ?, ?)
            """;

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, product.getName());
            statement.setDouble(2, product.getPrice());
            statement.setInt(3, product.getQuantity());

            statement.executeUpdate();

            System.out.println("Product added successfully!");

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // READ: Get all products
    public List<Product> getAllProducts() {

        List<Product> products = new ArrayList<>();

        String sql = "SELECT * FROM PRODUCTS ORDER BY ID";

        try (Connection connection = DatabaseConnection.getConnection();
             Statement statement = connection.createStatement();
             ResultSet result = statement.executeQuery(sql)) {

            while (result.next()) {

                Product product = new Product(
                        result.getInt("ID"),
                        result.getString("NAME"),
                        result.getDouble("PRICE"),
                        result.getInt("QUANTITY")
                );

                products.add(product);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return products;
    }

    // UPDATE: Update a product
    public void updateProduct(Product product) {

        String sql = """
            UPDATE PRODUCTS
            SET NAME = ?, PRICE = ?, QUANTITY = ?
            WHERE ID = ?
            """;

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setString(1, product.getName());
            statement.setDouble(2, product.getPrice());
            statement.setInt(3, product.getQuantity());
            statement.setInt(4, product.getId());

            statement.executeUpdate();

            System.out.println("Product updated successfully!");

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // DELETE: Delete a product
    public void deleteProduct(int id) {

        String sql = "DELETE FROM PRODUCTS WHERE ID = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, id);
            statement.executeUpdate();

            System.out.println("Product deleted successfully!");

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // READ: Get one product by ID
    public Product getProductById(int id) {

        String sql = "SELECT * FROM PRODUCTS WHERE ID = ?";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, id);

            try (ResultSet result = statement.executeQuery()) {

                if (result.next()) {
                    return new Product(
                            result.getInt("ID"),
                            result.getString("NAME"),
                            result.getDouble("PRICE"),
                            result.getInt("QUANTITY")
                    );
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }
}

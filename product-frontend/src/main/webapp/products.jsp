
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="enis.tn.model.Product" %>

<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <title>Product Management</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f4f6f9;
            margin: 0;
            padding: 30px;
        }

        .container {
            max-width: 1000px;
            margin: auto;
        }

        h1 {
            color: #263445;
        }

        .card {
            background: white;
            padding: 25px;
            margin-bottom: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }

        input {
            padding: 12px;
            width: 100%;
            margin: 8px 0 15px;
            border: 1px solid #ddd;
            border-radius: 5px;
        }

        button {
            background: #2563eb;
            color: white;
            padding: 12px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            padding: 14px;
            border-bottom: 1px solid #eee;
            text-align: left;
        }

        th {
            background: #f8fafc;
        }

        .total {
            color: #16a34a;
            font-weight: bold;
        }
    </style>
</head>

<body>

<div class="container">

    <h1>Product Management</h1>
    <p>Gestion simple des produits et du stock</p>

    <!-- Add Product Form -->
    <div class="card">

        <h2>Ajouter un produit</h2>

        <form action="${pageContext.request.contextPath}/products"
              method="POST">

            <label>Nom du produit</label>
            <input type="text" name="name"
                   placeholder="Ex: Laptop" required>

            <label>Prix</label>
            <input type="number" name="price"
                   step="0.01" min="0"
                   placeholder="Ex: 2500" required>

            <label>Quantité</label>
            <input type="number" name="quantity"
                   min="0"
                   placeholder="Ex: 10" required>

            <button type="submit">Ajouter le produit</button>

        </form>

    </div>

    <!-- Products Table -->
    <div class="card">

        <h2>Liste des produits</h2>

        <table>

            <thead>
                <tr>
                    <th>ID</th>
                    <th>Produit</th>
                    <th>Prix</th>
                    <th>Quantité</th>
                    <th>Valeur totale</th>
                </tr>
            </thead>

            <tbody>

            <%
                List<Product> products =
                    (List<Product>) request.getAttribute("products");

                double totalStock = 0;

                if (products != null && !products.isEmpty()) {

                    for (Product product : products) {

                        double total = product.getTotalValue();
                        totalStock += total;
            %>

                <tr>
                    <td><%= product.getId() %></td>
                    <td><%= product.getName() %></td>
                    <td><%= String.format("%.2f", product.getPrice()) %></td>
                    <td><%= product.getQuantity() %></td>
                    <td class="total">
                        <%= String.format("%.2f", total) %>
                    </td>
                </tr>

            <%
                    }

                } else {
            %>

                <tr>
                    <td colspan="5">
                        Aucun produit disponible.
                    </td>
                </tr>

            <%
                }
            %>

            </tbody>

        </table>

        <h3>
            Valeur totale du stock :
            <span class="total">
                <%= String.format("%.2f", totalStock) %>
            </span>
        </h3>

    </div>

</div>

</body>
</html>

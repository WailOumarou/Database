-- Solutions SQL pour les 100 questions

-- Question 1: Tüm verileri göster / Show all data
SELECT * FROM film;

-- Question 2: Her filmdeki oyuncuları listele / List actors in each film
SELECT f.title, a.first_name, a.last_name 
FROM film f 
JOIN film_actor fa ON f.film_id = fa.film_id 
JOIN actor a ON fa.actor_id = a.actor_id;

-- Question 3: Her filmde kaç oyuncu oynadı? / How many actors in each film?
SELECT f.title, COUNT(fa.actor_id) as actor_count 
FROM film f 
JOIN film_actor fa ON f.film_id = fa.film_id 
GROUP BY f.title;

-- Question 4: Her oyuncu kaç filmde oynadı? / How many films per actor?
SELECT a.first_name, a.last_name, COUNT(fa.film_id) as film_count 
FROM actor a 
JOIN film_actor fa ON a.actor_id = fa.actor_id 
GROUP BY a.actor_id;

-- Question 5: Envanterde olmayan filmler var mı ve varsa kaç tane? / Films not in inventory
SELECT COUNT(*) as count 
FROM film f 
LEFT JOIN inventory i ON f.film_id = i.film_id 
WHERE i.inventory_id IS NULL;

-- Question 6: Kiralanabilir olan her filmin kaç kez kiralandığını ve toplam gelirlerini getirin / Rental count and revenue per film
SELECT f.title, COUNT(r.rental_id) as rental_count, SUM(p.amount) as total_revenue 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN payment p ON r.rental_id = p.rental_id 
GROUP BY f.film_id;

-- Question 7: Envanterde olmayan filmlerin kira oranlarını getirin / Rental rates of films not in inventory
SELECT f.title, f.rental_rate 
FROM film f 
LEFT JOIN inventory i ON f.film_id = i.film_id 
WHERE i.inventory_id IS NULL;

-- Question 8: Birden fazla DVD'yi iade etmeyen kaç müşteri var? / Customers with more than one unreturned DVD
SELECT COUNT(DISTINCT r.customer_id) as customer_count 
FROM rental r 
WHERE r.return_date IS NULL 
GROUP BY r.customer_id 
HAVING COUNT(r.rental_id) > 1;

-- Question 9: Her müşteri kaç film kiraladı? / How many films per customer?
SELECT c.first_name, c.last_name, COUNT(r.rental_id) as rental_count 
FROM customer c 
JOIN rental r ON c.customer_id = r.customer_id 
GROUP BY c.customer_id;

-- Question 10: Türlerine göre en çok kiralanan filmler ve bunlara ne kadar ödendi? / Most rented films by category and revenue
SELECT c.name as category, f.title, COUNT(r.rental_id) as rental_count, SUM(p.amount) as revenue 
FROM category c 
JOIN film_category fc ON c.category_id = fc.category_id 
JOIN film f ON fc.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN payment p ON r.rental_id = p.rental_id 
GROUP BY c.name, f.title;

-- Question 11: Tür ve Tarihe Göre Kiralama Sayısı ve Gelir / Rental count and revenue by category and date
SELECT c.name, DATE(r.rental_date) as rental_date, COUNT(r.rental_id) as rental_count, SUM(p.amount) as revenue 
FROM category c 
JOIN film_category fc ON c.category_id = fc.category_id 
JOIN film f ON fc.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN payment p ON r.rental_id = p.rental_id 
GROUP BY c.name, DATE(r.rental_date);

-- Question 12: Kiralanabilir Filmler İçin Türlerine Göre Her Filmin Kaç Kez Kiralandığı / Rental count per film by category
SELECT c.name, f.title, COUNT(r.rental_id) as rental_count 
FROM category c 
JOIN film_category fc ON c.category_id = fc.category_id 
JOIN film f ON fc.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
GROUP BY c.name, f.title;

-- Question 13: En çok rafta bekleyen filmler / Most rented films
SELECT f.title, COUNT(r.rental_id) as rental_count 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
GROUP BY f.film_id 
ORDER BY rental_count DESC;

-- Question 14: Geç, Erken ve Zamanında İade Edilen Kiralanmış Filmler / Late, early, and on-time returns
SELECT f.title, r.rental_date, r.return_date, f.rental_duration,
CASE 
    WHEN r.return_date > DATE(r.rental_date, '+' || f.rental_duration || ' days') THEN 'Late'
    WHEN r.return_date < DATE(r.rental_date, '+' || f.rental_duration || ' days') THEN 'Early'
    ELSE 'On Time'
END as return_status 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id;

-- Question 15: Hangi müşteri en çok DVD kiralamış? / Which customer rented the most DVDs?
SELECT c.first_name, c.last_name, COUNT(r.rental_id) as rental_count 
FROM customer c 
JOIN rental r ON c.customer_id = r.customer_id 
GROUP BY c.customer_id 
ORDER BY rental_count DESC LIMIT 1;

-- Question 16: En popüler film kategorisi nedir? / What is the most popular film category?
SELECT c.name, COUNT(r.rental_id) as rental_count 
FROM category c 
JOIN film_category fc ON c.category_id = fc.category_id 
JOIN film f ON fc.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
GROUP BY c.name 
ORDER BY rental_count DESC LIMIT 1;

-- Question 17: Hangi çalışan en çok kiralama işlemi gerçekleştirmiş? / Which staff member processed the most rentals?
SELECT s.first_name, s.last_name, COUNT(r.rental_id) as rental_count 
FROM staff s 
JOIN rental r ON s.staff_id = r.staff_id 
GROUP BY s.staff_id 
ORDER BY rental_count DESC LIMIT 1;

-- Question 18: En çok geliri hangi film getirmiş? / Which film generated the most revenue?
SELECT f.title, SUM(p.amount) as total_revenue 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN payment p ON r.rental_id = p.rental_id 
GROUP BY f.film_id 
ORDER BY total_revenue DESC LIMIT 1;

-- Question 19: Her müşteri için toplam harcama miktarını bulun / Find total spending per customer
SELECT c.first_name, c.last_name, SUM(p.amount) as total_spent 
FROM customer c 
JOIN payment p ON c.customer_id = p.customer_id 
GROUP BY c.customer_id;

-- Question 20: Her kategorideki toplam kiralama sayısını ve gelirleri bulun / Total rentals and revenue per category
SELECT c.name, COUNT(r.rental_id) as rental_count, SUM(p.amount) as total_revenue 
FROM category c 
JOIN film_category fc ON c.category_id = fc.category_id 
JOIN film f ON fc.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN payment p ON r.rental_id = p.rental_id 
GROUP BY c.name;

-- Question 21: En uzun süre kirada kalmış filmleri bulun / Find films with longest rental duration
SELECT f.title, JULIANDAY(r.return_date) - JULIANDAY(r.rental_date) as rental_duration_days 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
WHERE r.return_date IS NOT NULL 
ORDER BY rental_duration_days DESC;

-- Question 22: En az kiralanan 5 film hangileridir? / Which are the 5 least rented films?
SELECT f.title, COUNT(r.rental_id) as rental_count 
FROM film f 
LEFT JOIN inventory i ON f.film_id = i.film_id 
LEFT JOIN rental r ON i.inventory_id = r.inventory_id 
GROUP BY f.film_id 
ORDER BY rental_count ASC LIMIT 5;

-- Question 24: En fazla kazanç sağlayan 5 müşteriyi bulun / Find top 5 customers by revenue
SELECT c.first_name, c.last_name, SUM(p.amount) as total_spent 
FROM customer c 
JOIN payment p ON c.customer_id = p.customer_id 
GROUP BY c.customer_id 
ORDER BY total_spent DESC LIMIT 5;

-- Question 25: Her filmin ortalama kiralanma süresini bulun / Average rental duration per film
SELECT f.title, AVG(JULIANDAY(r.return_date) - JULIANDAY(r.rental_date)) as avg_rental_duration 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
WHERE r.return_date IS NOT NULL 
GROUP BY f.film_id;

-- Question 26: Her türde en popüler filmi bulun / Find most popular film in each category
SELECT c.name, f.title, COUNT(r.rental_id) as rental_count 
FROM category c 
JOIN film_category fc ON c.category_id = fc.category_id 
JOIN film f ON fc.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
GROUP BY c.name, f.title 
HAVING COUNT(r.rental_id) = (
    SELECT MAX(rental_count) 
    FROM (
        SELECT COUNT(r2.rental_id) as rental_count 
        FROM category c2 
        JOIN film_category fc2 ON c2.category_id = fc2.category_id 
        JOIN film f2 ON fc2.film_id = f2.film_id 
        JOIN inventory i2 ON f2.film_id = i2.film_id 
        JOIN rental r2 ON i2.inventory_id = r2.inventory_id 
        WHERE c2.category_id = c.category_id 
        GROUP BY f2.film_id
    ) sub
);

-- Question 27: Her türde en fazla gelir sağlayan filmi bulun / Find highest revenue film in each category
SELECT c.name, f.title, SUM(p.amount) as total_revenue 
FROM category c 
JOIN film_category fc ON c.category_id = fc.category_id 
JOIN film f ON fc.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN payment p ON r.rental_id = p.rental_id 
GROUP BY c.name, f.title 
HAVING SUM(p.amount) = (
    SELECT MAX(total_revenue) 
    FROM (
        SELECT SUM(p2.amount) as total_revenue 
        FROM category c2 
        JOIN film_category fc2 ON c2.category_id = fc2.category_id 
        JOIN film f2 ON fc2.film_id = f2.film_id 
        JOIN inventory i2 ON f2.film_id = i2.film_id 
        JOIN rental r2 ON i2.inventory_id = r2.inventory_id 
        JOIN payment p2 ON r2.rental_id = p2.rental_id 
        WHERE c2.category_id = c.category_id 
        GROUP BY f2.film_id
    ) sub
);

-- Question 28: En çok DVD iade etmeyen müşteriyi bulun / Find customer with most unreturned DVDs
SELECT c.first_name, c.last_name, COUNT(r.rental_id) as unreturned_count 
FROM customer c 
JOIN rental r ON c.customer_id = r.customer_id 
WHERE r.return_date IS NULL 
GROUP BY c.customer_id 
ORDER BY unreturned_count DESC LIMIT 1;

-- Question 29: En fazla kiralama yapan 5 çalışanı bulun / Find top 5 staff by rentals
SELECT s.first_name, s.last_name, COUNT(r.rental_id) as rental_count 
FROM staff s 
JOIN rental r ON s.staff_id = r.staff_id 
GROUP BY s.staff_id 
ORDER BY rental_count DESC LIMIT 5;

-- Question 30: En fazla kiralama yapan 5 müşteri hangi şubeden kiralama yapmış? / Which store did top 5 customers rent from?
SELECT c.first_name, c.last_name, s.store_id, COUNT(r.rental_id) as rental_count 
FROM customer c 
JOIN rental r ON c.customer_id = r.customer_id 
JOIN inventory i ON r.inventory_id = i.inventory_id 
JOIN store s ON i.store_id = s.store_id 
GROUP BY c.customer_id, s.store_id 
ORDER BY rental_count DESC LIMIT 5;

-- Question 31: Her türde en az kiralanan filmi bulun / Find least rented film in each category
SELECT c.name, f.title, COUNT(r.rental_id) as rental_count 
FROM category c 
JOIN film_category fc ON c.category_id = fc.category_id 
JOIN film f ON fc.film_id = f.film_id 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
GROUP BY c.name, f.title 
HAVING COUNT(r.rental_id) = (
    SELECT MIN(rental_count) 
    FROM (
        SELECT COUNT(r2.rental_id) as rental_count 
        FROM category c2 
        JOIN film_category fc2 ON c2.category_id = fc2.category_id 
        JOIN film f2 ON fc2.film_id = f2.film_id 
        JOIN inventory i2 ON f2.film_id = i2.film_id 
        JOIN rental r2 ON i2.inventory_id = r2.inventory_id 
        WHERE c2.category_id = c.category_id 
        GROUP BY f2.film_id
    ) sub
);

-- Question 32: En çok kiralama yapan 5 müşteri hangi şehirde? / Which city are top 5 customers in?
SELECT c.first_name, c.last_name, city.city, COUNT(r.rental_id) as rental_count 
FROM customer c 
JOIN address a ON c.address_id = a.address_id 
JOIN city ON a.city_id = city.city_id 
JOIN rental r ON c.customer_id = r.customer_id 
GROUP BY c.customer_id, city.city 
ORDER BY rental_count DESC LIMIT 5;

-- Question 33: En çok kazanç sağlayan 5 müşteriyi hangi şehirde bulun? / In which city are top 5 revenue customers?
SELECT c.first_name, c.last_name, city.city, SUM(p.amount) as total_spent 
FROM customer c 
JOIN address a ON c.address_id = a.address_id 
JOIN city ON a.city_id = city.city_id 
JOIN payment p ON c.customer_id = p.customer_id 
GROUP BY c.customer_id, city.city 
ORDER BY total_spent DESC LIMIT 5;

-- Question 34: En çok kiralanan 5 filmi hangi şehirde bulun? / In which city are top 5 rented films?
SELECT f.title, city.city, COUNT(r.rental_id) as rental_count 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN store s ON i.store_id = s.store_id 
JOIN address a ON s.address_id = a.address_id 
JOIN city ON a.city_id = city.city_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
GROUP BY f.film_id, city.city 
ORDER BY rental_count DESC LIMIT 5;

-- Question 35: En az kiralanan 5 filmi hangi şehirde bulun? / In which city are 5 least rented films?
SELECT f.title, city.city, COUNT(r.rental_id) as rental_count 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN store s ON i.store_id = s.store_id 
JOIN address a ON s.address_id = a.address_id 
JOIN city ON a.city_id = city.city_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
GROUP BY f.film_id, city.city 
ORDER BY rental_count ASC LIMIT 5;

-- Question 36: En çok kazanç sağlayan 5 filmi hangi şehirde bulun? / In which city are top 5 revenue films?
SELECT f.title, city.city, SUM(p.amount) as total_revenue 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN store s ON i.store_id = s.store_id 
JOIN address a ON s.address_id = a.address_id 
JOIN city ON a.city_id = city.city_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN payment p ON r.rental_id = p.rental_id 
GROUP BY f.film_id, city.city 
ORDER BY total_revenue DESC LIMIT 5;

-- Question 37: En az kazanç sağlayan 5 filmi hangi şehirde bulun? / In which city are 5 least revenue films?
SELECT f.title, city.city, SUM(p.amount) as total_revenue 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN store s ON i.store_id = s.store_id 
JOIN address a ON s.address_id = a.address_id 
JOIN city ON a.city_id = city.city_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN payment p ON r.rental_id = p.rental_id 
GROUP BY f.film_id, city.city 
ORDER BY total_revenue ASC LIMIT 5;

-- Question 38: En fazla kiralama yapan müşteri hangi filmleri kiralamış? / Which films did the top renting customer rent?
SELECT c.first_name, c.last_name, f.title 
FROM customer c 
JOIN rental r ON c.customer_id = r.customer_id 
JOIN inventory i ON r.inventory_id = i.inventory_id 
JOIN film f ON i.film_id = f.film_id 
WHERE c.customer_id = (
    SELECT customer_id 
    FROM rental 
    GROUP BY customer_id 
    ORDER BY COUNT(rental_id) DESC LIMIT 1
);

-- Question 40: En çok kazanç sağlayan müşteri hangi filmleri kiralamış? / Which films did the top revenue customer rent?
SELECT c.first_name, c.last_name, f.title 
FROM customer c 
JOIN rental r ON c.customer_id = r.customer_id 
JOIN inventory i ON r.inventory_id = i.inventory_id 
JOIN film f ON i.film_id = f.film_id 
WHERE c.customer_id = (
    SELECT customer_id 
    FROM payment 
    GROUP BY customer_id 
    ORDER BY SUM(amount) DESC LIMIT 1
);

-- Question 41: En az kazanç sağlayan müşteri hangi filmleri kiralamış? / Which films did the least revenue customer rent?
SELECT c.first_name, c.last_name, f.title 
FROM customer c 
JOIN rental r ON c.customer_id = r.customer_id 
JOIN inventory i ON r.inventory_id = i.inventory_id 
JOIN film f ON i.film_id = f.film_id 
WHERE c.customer_id = (
    SELECT customer_id 
    FROM payment 
    GROUP BY customer_id 
    ORDER BY SUM(amount) ASC LIMIT 1
);

-- Question 42: En az kazanç sağlayan müşteri hangi türde en fazla film kiralamış? / Which category did the least revenue customer rent most from?
SELECT c.name, COUNT(r.rental_id) as rental_count 
FROM customer cu 
JOIN rental r ON cu.customer_id = r.customer_id 
JOIN inventory i ON r.inventory_id = i.inventory_id 
JOIN film f ON i.film_id = f.film_id 
JOIN film_category fc ON f.film_id = fc.film_id 
JOIN category c ON fc.category_id = c.category_id 
WHERE cu.customer_id = (
    SELECT customer_id 
    FROM payment 
    GROUP BY customer_id 
    ORDER BY SUM(amount) ASC LIMIT 1
) 
GROUP BY c.name 
ORDER BY rental_count DESC LIMIT 1;

-- Question 43: En çok kiralanan film hangi çalışan tarafından kiralanmış? / Which staff rented the most rented film?
SELECT s.first_name, s.last_name, f.title, COUNT(r.rental_id) as rental_count 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN staff s ON r.staff_id = s.staff_id 
WHERE f.film_id = (
    SELECT film_id 
    FROM inventory 
    JOIN rental ON inventory.inventory_id = rental.inventory_id 
    GROUP BY film_id 
    ORDER BY COUNT(rental_id) DESC LIMIT 1
) 
GROUP BY s.staff_id;

-- Question 44: En az kiralanan film hangi çalışan tarafından kiralanmış? / Which staff rented the least rented film?
SELECT s.first_name, s.last_name, f.title, COUNT(r.rental_id) as rental_count 
FROM film f 
JOIN inventory i ON f.film_id = i.film_id 
JOIN rental r ON i.inventory_id = r.inventory_id 
JOIN staff s ON r.staff_id = s.staff_id 
WHERE f.film_id = (
    SELECT film_id 
    FROM inventory 
    JOIN rental ON inventory.inventory_id = rental.inventory_id 
    GROUP BY film_id 
    ORDER BY COUNT(rental_id) ASC LIMIT 1
) 
GROUP BY s.staff_id;

-- Question 45: En çok kazanç sağlayan film hangi
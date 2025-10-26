const express = require('express');
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const dotenv = require('dotenv');
const helmet = require('helmet');
const cors = require('cors');
const multer = require('multer');
const path = require('path');

dotenv.config();

const app = express();
app.use(helmet());
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static('uploads'));

const PORT = process.env.PORT || 4000;
const MONGODB_URI = process.env.MONGODB_URI;
const JWT_SECRET = process.env.JWT_SECRET;

mongoose.connect(MONGODB_URI, { useNewUrlParser: true, useUnifiedTopology: true })
  .then(() => console.log('Connected to MongoDB'))
  .catch(err => console.error('MongoDB connection error:', err));

const userSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  role: { type: String, enum: ['farmer','buyer'], required: true }
});
const User = mongoose.model('User', userSchema);

const cropSchema = new mongoose.Schema({
  name: { type: String, required: true },
  price: { type: Number, required: true },
  quantity: { type: Number, required: true },
  unit: { type: String, required: true },
  photoUrl: { type: String, default: '' },
  farmerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true }
});
const Crop = mongoose.model('Crop', cropSchema);

const orderSchema = new mongoose.Schema({
  cropId: { type: mongoose.Schema.Types.ObjectId, ref: 'Crop', required: true },
  buyerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  quantity: { type: Number, required: true },
  createdAt: { type: Date, default: Date.now },
  status: { type: String, enum: ['Pending','Accepted','Delivered','Canceled'], default: 'Pending' }
});
const Order = mongoose.model('Order', orderSchema);

const ratingSchema = new mongoose.Schema({
  cropId: { type: mongoose.Schema.Types.ObjectId, ref: 'Crop', required: true },
  buyerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  rating: { type: Number, required: true, min: 1, max: 5 },
  comment: { type: String, default: '' },
  createdAt: { type: Date, default: Date.now }
});
const Rating = mongoose.model('Rating', ratingSchema);

const storage = multer.diskStorage({
  destination: './uploads/',
  filename: (req, file, cb) => {
    cb(null, Date.now() + path.extname(file.originalname));
  }
});
const upload = multer({ storage: storage });

app.post('/api/signup', async (req, res) => {
  try {
    const { email, password, role } = req.body;
    const hashedPassword = await bcrypt.hash(password, 10);
    const user = new User({ email, password: hashedPassword, role });
    await user.save();
    const token = jwt.sign({ id: user._id, role: user.role }, JWT_SECRET);
    res.status(201).json({ token, id: user._id, role: user.role });
  } catch (error) {
    res.status(400).json({ message: 'Email already exists' });
  }
});

app.post('/api/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = await User.findOne({ email });
    if (!user || !(await bcrypt.compare(password, user.password))) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }
    const token = jwt.sign({ id: user._id, role: user.role }, JWT_SECRET);
    res.json({ token, id: user._id, role: user.role });
  } catch (error) {
    res.status(500).json({ message: 'Server error' });
  }
});

app.post('/api/crops', upload.single('photo'), async (req, res) => {
  try {
    const { name, price, quantity, unit } = req.body;
    const photoUrl = req.file ? `/uploads/${req.file.filename}` : '';
    const authHeader = req.headers['authorization'];
    if (!authHeader || !authHeader.startsWith('Bearer')) return res.status(401).json({ message: 'Unauthorized' });
    const token = authHeader.split(' ')[1];
    const decoded = jwt.verify(token, JWT_SECRET);
    if (decoded.role !== 'farmer') return res.status(403).json({ message: 'Forbidden' });
    const crop = new Crop({ name, price: parseFloat(price), quantity: parseInt(quantity), unit, photoUrl, farmerId: decoded.id });
    await crop.save();
    res.status(201).json(crop);
  } catch (error) {
    res.status(500).json({ message: 'Error adding crop' });
  }
});

app.get('/api/crops', async (req, res) => {
  try {
    const crops = await Crop.find().populate('farmerId', 'email');
    res.json(crops);
  } catch (error) {
    res.status(500).json({ message: 'Error fetching crops' });
  }
});

app.post('/api/orders', async (req, res) => {
  try {
    const { cropId, quantity } = req.body;
    const authHeader = req.headers['authorization'];
    if (!authHeader || !authHeader.startsWith('Bearer')) return res.status(401).json({ message: 'Unauthorized' });
    const token = authHeader.split(' ')[1];
    const decoded = jwt.verify(token, JWT_SECRET);
    if (decoded.role !== 'buyer') return res.status(403).json({ message: 'Forbidden' });
    const crop = await Crop.findById(cropId);
    if (!crop || crop.quantity < quantity) return res.status(400).json({ message: 'Insufficient quantity' });
    const order = new Order({ cropId, buyerId: decoded.id, quantity });
    await order.save();
    crop.quantity -= quantity;
    await crop.save();
    res.status(201).json(order);
  } catch (error) {
    res.status(500).json({ message: 'Error placing order' });
  }
});

app.post('/api/ratings', async (req, res) => {
  try {
    const { cropId, rating, comment } = req.body;
    const authHeader = req.headers['authorization'];
    if (!authHeader || !authHeader.startsWith('Bearer')) return res.status(401).json({ message: 'Unauthorized' });
    const token = authHeader.split(' ')[1];
    const decoded = jwt.verify(token, JWT_SECRET);
    if (decoded.role !== 'buyer') return res.status(403).json({ message: 'Forbidden' });
    const ratingDoc = new Rating({ cropId, buyerId: decoded.id, rating, comment });
    await ratingDoc.save();
    res.status(201).json(ratingDoc);
  } catch (error) {
    res.status(500).json({ message: 'Error adding rating' });
  }
});

app.get('/api/market-prices', (req, res) => {
  const prices = {
    rice: { min: 55, max: 80, unit: 'Tk/kg' },
    wheat: { min: 40, max: 50, unit: 'Tk/kg' }
  };
  res.json(prices);
});

app.listen(PORT, () => console.log(`Server running on port ${PORT}`));
